#!/usr/bin/env bash
# Checks the local workshop toolchain, then registry access through the tools
# themselves. Read-only: nothing is installed or changed.

# ---------------------------------------------------------------------------
# Local toolchain checks. Never abort: every problem is reported and counted.
# ---------------------------------------------------------------------------
tool_ok=0; tool_bad=0
t_ok()  { printf "%-45s %s\n" "$1" "OK ($2)"; tool_ok=$((tool_ok+1)); }
t_bad() { printf "%-45s %s\n" "$1" "$2"; tool_bad=$((tool_bad+1)); }

# check_tool LABEL CMD [ARGS...]: present on PATH and runs.
check_tool() {
  local label=$1 cmd=$2; shift 2
  if ! command -v "$cmd" >/dev/null 2>&1; then
    t_bad "$label" "MISSING (not on PATH)"; return
  fi
  local out v
  if ! out=$("$cmd" "$@" 2>&1) || [[ -z "$out" ]]; then
    t_bad "$label" "NOT CONFIGURED ($cmd found but won't run)"; return
  fi
  v=$(head -n1 <<<"$out")
  t_ok "$label" "$v"
}

printf "%-45s %s\n" "TOOL" "RESULT"
printf "%-45s %s\n" "----" "------"

# Git
check_tool "git" git --version

# Python 3.11+ and uv
py=$(command -v python3 || command -v python)
if [[ -z "$py" ]]; then
  t_bad "python" "MISSING (try: uv python install)"
else
  pyver=$("$py" -c 'import sys; print("%d.%d.%d" % sys.version_info[:3])' 2>/dev/null)
  if [[ -z "$pyver" ]]; then
    t_bad "python" "NOT CONFIGURED ($py found but won't run)"
  elif "$py" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)' 2>/dev/null; then
    t_ok "python" "$pyver"
  else
    t_bad "python" "TOO OLD ($pyver, need 3.11+)"
  fi
fi
check_tool "uv" uv --version
check_tool "uvx" uvx --version
check_tool "specify" specify --version

# Node.js
check_tool "node" node -v
check_tool "npm" npm -v
check_tool "bun" bun --version

# Go (optional)
check_tool "go (optional)" go version

# Java (optional): JDK 21, JAVA_HOME, Maven
if ! command -v java >/dev/null 2>&1; then
  t_bad "java (optional)" "MISSING (not on PATH)"
else
  jline=$(java -version 2>&1 | head -n1)
  jmajor=$(sed -E -n 's/.*version "([0-9]+).*/\1/p' <<<"$jline")
  if [[ -z "$jmajor" ]]; then
    t_bad "java (optional)" "NOT CONFIGURED (java found but no working runtime)"
  elif (( jmajor < 21 )); then
    t_bad "java (optional)" "TOO OLD ($jline, need 21+)"
  else
    t_ok "java (optional)" "$jline"
  fi
fi
check_tool "javac (JDK, optional)" javac -version
if [[ -z "$JAVA_HOME" ]]; then
  t_bad "JAVA_HOME (optional)" "NOT SET"
elif [[ -x "$JAVA_HOME/bin/java" || -x "$JAVA_HOME/bin/java.exe" ]]; then
  t_ok "JAVA_HOME (optional)" "$JAVA_HOME"
else
  t_bad "JAVA_HOME (optional)" "INVALID ($JAVA_HOME has no bin/java)"
fi
check_tool "mvn (optional)" mvn --version

# .NET (optional): SDK 10+
if ! command -v dotnet >/dev/null 2>&1; then
  t_bad "dotnet (optional)" "MISSING (not on PATH)"
else
  dver=$(dotnet --version 2>/dev/null | head -n1)
  dmajor=${dver%%.*}
  if [[ ! "$dmajor" =~ ^[0-9]+$ ]]; then
    t_bad "dotnet (optional)" "NOT CONFIGURED (dotnet found but no SDK)"
  elif (( dmajor < 10 )); then
    t_bad "dotnet (optional)" "TOO OLD ($dver, need 10+)"
  else
    t_ok "dotnet (optional)" "$dver"
  fi
fi

# ---------------------------------------------------------------------------
# Registry access through the tools themselves (honours their own proxy/cert
# config). Read-only: nothing is installed.
# Skipped when the tool is missing, since that is already reported above.
# ---------------------------------------------------------------------------
tmo() {  # run with a timeout (TMO_SECS, default 30s) when a timeout command exists
  local secs=${TMO_SECS:-30}
  if command -v timeout >/dev/null 2>&1; then timeout "$secs" "$@"
  elif command -v gtimeout >/dev/null 2>&1; then gtimeout "$secs" "$@"
  else "$@"; fi
}

# reg_check LABEL REQUIRED_CMD CMD [ARGS...]
reg_check() {
  local label=$1 req=$2; shift 2
  if ! command -v "$req" >/dev/null 2>&1; then
    printf "%-45s %s\n" "$label" "SKIPPED ($req not installed)"; return
  fi
  local out
  if out=$(tmo "$@" 2>&1); then
    t_ok "$label" "reachable"
  else
    t_bad "$label" "FAILED: $(grep -v 'complete log' <<<"$out" | tail -n1 | cut -c1-70)"
  fi
}

echo
printf "%-45s %s\n" "REGISTRY VIA TOOL" "RESULT"
printf "%-45s %s\n" "-----------------" "------"
reg_check "npm -> registry.npmjs.org" npm npm ping --fetch-retries=0
reg_check "uv -> pypi.org" uv bash -c 'echo requests | uv pip compile - --no-cache -q'
reg_check "go -> proxy.golang.org (optional)" go bash -c '
  d=$(mktemp -d); cd "$d" || exit 1
  GOMODCACHE="$d/mod" GOFLAGS=-modcacherw go list -m -json golang.org/x/text@latest
  r=$?; rm -rf "$d"; exit $r'
# dotnet exits 0 even when a source is unreachable, so look for the package in
# its JSON output instead; on failure print NuGet's error text.
reg_check "dotnet -> NuGet (optional)" dotnet bash -c '
  out=$(DOTNET_NOLOGO=1 dotnet package search Newtonsoft.Json --take 1 --format json 2>&1)
  grep -q "\"id\": *\"Newtonsoft.Json\"" <<<"$out" && exit 0
  msg=$(grep -o "\"text\": *\"[^\"]*" <<<"$out" | head -n1 | sed "s/.*\"text\": *\"//")
  echo "${msg:-$(tail -n1 <<<"$out")}"; exit 1'

# Maven: fetch one small artifact into a throwaway local repo (~/.m2 untouched).
# Downloads ~25 MB (the dependency plugin), so it gets a longer timeout.
TMO_SECS=90 reg_check "mvn -> Maven Central (optional)" mvn bash -c '
  d=$(mktemp -d); cd "$d" || exit 1
  out=$(mvn -B -q -Dmaven.repo.local="$d/repo" dependency:get -Dartifact=junit:junit:4.13.2 -Dtransitive=false 2>&1); r=$?
  rm -rf "$d"
  [[ $r -eq 0 ]] && exit 0
  if grep -q "No plugin found for prefix" <<<"$out"; then
    echo "cannot download from Maven repos (check settings.xml mirror/proxy)"
  else
    grep -m1 "\[ERROR\]" <<<"$out" | sed "s/^\[ERROR\] *//"
  fi
  exit 1'

echo
echo "Tools OK: $tool_ok | Missing or misconfigured: $tool_bad"
exit 0
