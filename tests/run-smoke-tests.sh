#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

pass() { printf '[PASS] %s\n' "$1"; }
fail() { printf '[FAIL] %s\n' "$1" >&2; exit 1; }

bash -n "$ROOT_DIR/linux/linux-health-check.sh" || fail 'Linux script syntax'
pass 'Linux script syntax'
python3 -m json.tool "$ROOT_DIR/config/thresholds.json" >/dev/null || fail 'thresholds.json is valid JSON'
pass 'thresholds.json is valid JSON'

"$ROOT_DIR/linux/linux-health-check.sh" > "$TMP_DIR/terminal.txt" || fail 'Linux terminal mode'
grep -q 'CHECK' "$TMP_DIR/terminal.txt" || fail 'terminal output header'
grep -q 'DNS resolution' "$TMP_DIR/terminal.txt" || fail 'DNS check in terminal output'
pass 'Linux terminal mode'

"$ROOT_DIR/linux/linux-health-check.sh" --format html --output "$TMP_DIR/report.html" || fail 'Linux HTML mode'
grep -q 'Linux Health Report' "$TMP_DIR/report.html" || fail 'HTML report title'
pass 'Linux HTML mode'

for script in "$ROOT_DIR"/powershell/*.ps1; do
  grep -q 'Set-StrictMode' "$script" || fail "strict mode in $(basename "$script")"
  if [[ "$(basename "$script")" != 'Diagnostic.Common.ps1' ]]; then
    grep -q 'OutputFormat' "$script" || fail "output format in $(basename "$script")"
  fi
done
pass 'PowerShell scripts expose safe structured output'

grep -q 'function New-DiagnosticResult' "$ROOT_DIR/powershell/Diagnostic.Common.ps1" || fail 'common result schema'
grep -q 'Diagnostic.Common.ps1' "$ROOT_DIR/powershell/Invoke-EndpointHealthCheck.ps1" || fail 'orchestrator imports common schema'
grep -q 'Get-DiagnosticSummary' "$ROOT_DIR/powershell/Invoke-EndpointHealthCheck.ps1" || fail 'orchestrator summary'
pass 'Common result schema and aggregate summary'

printf '\nAll smoke tests passed.\n'
