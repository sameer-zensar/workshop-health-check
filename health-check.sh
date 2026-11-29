#!/usr/bin/env bash
# Tests outbound HTTPS (443) to workshop-essential domains.
# Wildcards are tested via a representative host.

DOMAINS=(
  # Copilot
  github.com
  api.github.com
  api.githubcopilot.com
  copilot-proxy.githubusercontent.com
  # Spec Kit
  pypi.org
  files.pythonhosted.org
  raw.githubusercontent.com
  # VS Code extensions
  marketplace.visualstudio.com
  main.vscode-cdn.net
  # Node / npm
  registry.npmjs.org
  # Install-time only
  astral.sh
  nodejs.org
  # Likely optional (telemetry)
  copilot-telemetry.githubusercontent.com
  origin-tracker.githubusercontent.com
  # Optional: Java, .NET, Go
  repo.maven.apache.org
  api.nuget.org
  proxy.golang.org
  sum.golang.org
)

pass=0; fail=0
printf "%-45s %s\n" "DOMAIN" "RESULT"
printf "%-45s %s\n" "------" "------"

for d in "${DOMAINS[@]}"; do
  # Any HTTP status (even 401/404) = reachable. 000 = no connection. 403 = likely proxy block.
  code=$(curl -s -o /dev/null -m 8 -w "%{http_code}" "https://$d/")
  if [[ "$code" == "000" ]]; then
    status="FAIL (no connection)"; ((fail++))
  elif [[ "$code" == "403" ]]; then
    status="BLOCKED? (403)"; ((fail++))
  else
    status="OK ($code)"; ((pass++))
  fi
  printf "%-45s %s\n" "$d" "$status"
done

echo
echo "Network passed: $pass | Failed: $fail"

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

echo
printf "%-45s %s\n" "TOOL" "RESULT"
printf "%-45s %s\n" "----" "------"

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

# ---------------------------------------------------------------------------
# Registry access through the tools themselves (honours their own proxy/cert
# config, unlike the curl checks above). Read-only: nothing is installed.
# Skipped when the tool is missing, since that is already reported above.
# ---------------------------------------------------------------------------
tmo() {  # run with a 30s timeout when a timeout command exists
  if command -v timeout >/dev/null 2>&1; then timeout 30 "$@"
  elif command -v gtimeout >/dev/null 2>&1; then gtimeout 30 "$@"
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

echo
echo "Tools OK: $tool_ok | Missing or misconfigured: $tool_bad"
exit 0
