# Windows (PowerShell 5.1 or 7) version of health-check.sh.
#   1. Local git / python / node / go / java / .NET setups.
#   2. Registry access through npm, uv, go, dotnet and mvn themselves.
# Problems are reported, never thrown. Never calls exit (it would close the terminal under irm | iex).

$ErrorActionPreference = 'Continue'

function Write-Row([string]$Left, [string]$Right) {
  Write-Host ('{0,-45} {1}' -f $Left, $Right)
}

# ---------------------------------------------------------------------------
# 1. Local toolchain
# ---------------------------------------------------------------------------
$script:toolOk = 0; $script:toolBad = 0
function T-Ok([string]$Label, [string]$Detail)  { Write-Row $Label "OK ($Detail)"; $script:toolOk++ }
function T-Bad([string]$Label, [string]$Detail) { Write-Row $Label $Detail;        $script:toolBad++ }

function Find-Tool([string]$Name) {
  (Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
}

# Runs a native program with a timeout. Returns @{ Ok; Out } and never throws.
function Invoke-Native {
  param([string]$File, [string[]]$Arguments = @(), [string]$StdIn = $null,
        [string]$Dir = $null, [int]$TimeoutSec = 30)
  $psi = [System.Diagnostics.ProcessStartInfo]::new($File)
  if ($null -ne $psi.ArgumentList) {
    foreach ($a in $Arguments) { $psi.ArgumentList.Add($a) }
  } else {
    # Windows PowerShell 5.1 (.NET Framework) has no ArgumentList: build a quoted string.
    $psi.Arguments = ($Arguments | ForEach-Object {
      if ($_ -match '[\s"]' -or $_ -eq '') { '"' + ($_ -replace '(\\*)"', '$1$1\"' -replace '(\\+)$', '$1$1') + '"' } else { $_ }
    }) -join ' '
  }
  $psi.RedirectStandardOutput = $true
  $psi.RedirectStandardError  = $true
  $psi.RedirectStandardInput  = ($null -ne $StdIn)
  $psi.UseShellExecute = $false
  if ($Dir) { $psi.WorkingDirectory = $Dir }
  try { $p = [System.Diagnostics.Process]::Start($psi) }
  catch { return [pscustomobject]@{ Ok = $false; Out = "cannot start: $($_.Exception.Message)" } }
  $o = $p.StandardOutput.ReadToEndAsync()
  $e = $p.StandardError.ReadToEndAsync()
  if ($null -ne $StdIn) { $p.StandardInput.Write($StdIn); $p.StandardInput.Close() }
  if (-not $p.WaitForExit($TimeoutSec * 1000)) {
    try { $p.Kill($true) } catch { try { $p.Kill() } catch {} }
    return [pscustomobject]@{ Ok = $false; Out = "timed out after ${TimeoutSec}s" }
  }
  $p.WaitForExit()
  [pscustomobject]@{ Ok = ($p.ExitCode -eq 0); Out = (($o.Result + "`n" + $e.Result).Trim()) }
}

function First-Line([string]$Text) { ($Text -split "`r?`n" | Where-Object { $_ } | Select-Object -First 1) }

# Present on PATH and runs successfully.
function Check-Tool([string]$Label, [string]$Cmd, [string[]]$Arguments) {
  $path = Find-Tool $Cmd
  if (-not $path) { T-Bad $Label 'MISSING (not on PATH)'; return }
  $r = Invoke-Native -File $path -Arguments $Arguments
  if (-not $r.Ok -or -not $r.Out) { T-Bad $Label "NOT CONFIGURED ($Cmd found but won't run)"; return }
  T-Ok $Label (First-Line $r.Out)
}

Write-Row 'TOOL' 'RESULT'
Write-Row '----' '------'

# Git
Check-Tool 'git' 'git' @('--version')

# Python 3.11+ and uv. The Microsoft Store "python" stub is found but won't run.
$py = $null
foreach ($n in 'python', 'python3') { $py = Find-Tool $n; if ($py) { break } }
if (-not $py) {
  T-Bad 'python' 'MISSING (try: uv python install)'
} else {
  $r = Invoke-Native -File $py -Arguments @('-c', 'import sys; print("%d.%d.%d" % sys.version_info[:3])')
  $ver = $null
  if ($r.Ok) { try { $ver = [version](First-Line $r.Out) } catch {} }
  if (-not $ver)                      { T-Bad 'python' "NOT CONFIGURED ($py found but won't run; Store stub?)" }
  elseif ($ver -ge [version]'3.11')   { T-Ok  'python' "$ver" }
  else                                { T-Bad 'python' "TOO OLD ($ver, need 3.11+)" }
}
Check-Tool 'uv'  'uv'  @('--version')
Check-Tool 'uvx' 'uvx' @('--version')
Check-Tool 'specify' 'specify' @('--version')

# Node.js
Check-Tool 'node' 'node' @('-v')
Check-Tool 'npm'  'npm'  @('-v')
Check-Tool 'bun'  'bun'  @('--version')

# Go (optional)
Check-Tool 'go (optional)' 'go' @('version')

# Java (optional): JDK 21, JAVA_HOME, Maven
$java = Find-Tool 'java'
if (-not $java) {
  T-Bad 'java (optional)' 'MISSING (not on PATH)'
} else {
  $r = Invoke-Native -File $java -Arguments @('-version')
  $line = First-Line $r.Out
  if ($r.Ok -and $line -match 'version "(\d+)') {
    if ([int]$Matches[1] -lt 21) { T-Bad 'java (optional)' "TOO OLD ($line, need 21+)" }
    else                         { T-Ok  'java (optional)' $line }
  } else {
    T-Bad 'java (optional)' 'NOT CONFIGURED (java found but no working runtime)'
  }
}
Check-Tool 'javac (JDK, optional)' 'javac' @('-version')
if (-not $env:JAVA_HOME) {
  T-Bad 'JAVA_HOME (optional)' 'NOT SET'
} elseif (Test-Path (Join-Path $env:JAVA_HOME 'bin\java.exe')) {
  T-Ok 'JAVA_HOME (optional)' $env:JAVA_HOME
} else {
  T-Bad 'JAVA_HOME (optional)' "INVALID ($($env:JAVA_HOME) has no bin\java.exe)"
}
Check-Tool 'mvn (optional)' 'mvn' @('--version')

# .NET (optional): SDK 10+
$dotnet = Find-Tool 'dotnet'
if (-not $dotnet) {
  T-Bad 'dotnet (optional)' 'MISSING (not on PATH)'
} else {
  $r = Invoke-Native -File $dotnet -Arguments @('--version')
  $line = First-Line $r.Out
  if ($r.Ok -and $line -match '^(\d+)\.') {
    if ([int]$Matches[1] -lt 10) { T-Bad 'dotnet (optional)' "TOO OLD ($line, need 10+)" }
    else                         { T-Ok  'dotnet (optional)' $line }
  } else {
    T-Bad 'dotnet (optional)' 'NOT CONFIGURED (dotnet found but no SDK)'
  }
}

# ---------------------------------------------------------------------------
# 2. Registry access through the tools themselves (honours their own proxy/cert
#    config). Read-only: nothing is installed.
#    Skipped when the tool is missing (already reported above).
# ---------------------------------------------------------------------------
function Reg-Check([string]$Label, [string]$Cmd, [string[]]$Arguments, [string]$StdIn = $null, [string]$Dir = $null) {
  $path = Find-Tool $Cmd
  if (-not $path) { Write-Row $Label "SKIPPED ($Cmd not installed)"; return }
  $r = Invoke-Native -File $path -Arguments $Arguments -StdIn $StdIn -Dir $Dir
  if ($r.Ok) { T-Ok $Label 'reachable'; return }
  $msg = ($r.Out -split "`r?`n" | Where-Object { $_ -and $_ -notmatch 'complete log' } | Select-Object -Last 1)
  if ($msg.Length -gt 70) { $msg = $msg.Substring(0, 70) }
  T-Bad $Label "FAILED: $msg"
}

Write-Host ''
Write-Row 'REGISTRY VIA TOOL' 'RESULT'
Write-Row '-----------------' '------'
Reg-Check 'npm -> registry.npmjs.org' 'npm' @('ping', '--fetch-retries=0')
Reg-Check 'uv -> pypi.org' 'uv' @('pip', 'compile', '-', '--no-cache', '-q') -StdIn "requests`n"

# Go: temporary module cache and working dir so nothing is cached or picked up.
$goTmp = Join-Path ([System.IO.Path]::GetTempPath()) ("hc-go-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $goTmp -Force | Out-Null
$oldCache = $env:GOMODCACHE; $oldFlags = $env:GOFLAGS
$env:GOMODCACHE = Join-Path $goTmp 'mod'; $env:GOFLAGS = '-modcacherw'
try {
  Reg-Check 'go -> proxy.golang.org (optional)' 'go' @('list', '-m', '-json', 'golang.org/x/text@latest') -Dir $goTmp
} finally {
  $env:GOMODCACHE = $oldCache; $env:GOFLAGS = $oldFlags
  Remove-Item -Recurse -Force $goTmp -ErrorAction SilentlyContinue
}

# .NET: dotnet exits 0 even when a source is unreachable, so look for the package
# in its JSON output instead; on failure show NuGet's error text.
$dnLabel = 'dotnet -> NuGet (optional)'
$dn = Find-Tool 'dotnet'
if (-not $dn) {
  Write-Row $dnLabel 'SKIPPED (dotnet not installed)'
} else {
  $oldLogo = $env:DOTNET_NOLOGO; $env:DOTNET_NOLOGO = '1'
  try {
    $r = Invoke-Native -File $dn -Arguments @('package', 'search', 'Newtonsoft.Json', '--take', '1', '--format', 'json')
  } finally { $env:DOTNET_NOLOGO = $oldLogo }
  if ($r.Out -match '"id":\s*"Newtonsoft\.Json"') {
    T-Ok $dnLabel 'reachable'
  } else {
    if ($r.Out -match '"text":\s*"([^"]*)') { $msg = $Matches[1] }
    else { $msg = ($r.Out -split "`r?`n" | Where-Object { $_ } | Select-Object -Last 1) }
    if ($msg.Length -gt 70) { $msg = $msg.Substring(0, 70) }
    T-Bad $dnLabel "FAILED: $msg"
  }
}

# Maven: fetch one small artifact into a throwaway local repo (~/.m2 untouched).
# Downloads ~25 MB (the dependency plugin), so it gets a longer timeout.
$mvnLabel = 'mvn -> Maven Central (optional)'
$mvn = Find-Tool 'mvn'
if (-not $mvn) {
  Write-Row $mvnLabel 'SKIPPED (mvn not installed)'
} else {
  $mvnTmp = Join-Path ([System.IO.Path]::GetTempPath()) ("hc-mvn-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $mvnTmp -Force | Out-Null
  try {
    $r = Invoke-Native -File $mvn -Dir $mvnTmp -TimeoutSec 90 -Arguments @(
      '-B', '-q', "-Dmaven.repo.local=$(Join-Path $mvnTmp 'repo')",
      'dependency:get', '-Dartifact=junit:junit:4.13.2', '-Dtransitive=false')
  } finally {
    Remove-Item -Recurse -Force $mvnTmp -ErrorAction SilentlyContinue
  }
  if ($r.Ok) {
    T-Ok $mvnLabel 'reachable'
  } else {
    if ($r.Out -match 'No plugin found for prefix') { $msg = 'cannot download from Maven repos (check settings.xml mirror/proxy)' }
    else {
      $msg = ($r.Out -split "`r?`n" | Where-Object { $_ -match '\[ERROR\]' } | Select-Object -First 1) -replace '^\[ERROR\]\s*', ''
      if (-not $msg) { $msg = First-Line $r.Out }
    }
    if ($msg.Length -gt 70) { $msg = $msg.Substring(0, 70) }
    T-Bad $mvnLabel "FAILED: $msg"
  }
}

Write-Host ''
Write-Host "Tools OK: $($script:toolOk) | Missing or misconfigured: $($script:toolBad)"
