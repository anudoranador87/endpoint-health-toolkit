#!/usr/bin/env bash
set -Eeuo pipefail

FORMAT=terminal
OUTPUT=''
while [[ $# -gt 0 ]]; do
  case "$1" in
    --format) FORMAT="${2,,}"; shift 2;;
    --output) OUTPUT="$2"; shift 2;;
    -h|--help) printf 'Usage: %s [--format terminal|html] [--output path]\n' "$0"; exit 0;;
    *) printf 'Unknown argument: %s\n' "$1" >&2; exit 2;;
  esac
done
[[ "$FORMAT" == terminal || "$FORMAT" == html ]] || { echo 'Format must be terminal or html' >&2; exit 2; }

rows=()
add_row(){ rows+=("$1|$2|$3|$4"); }
add_row 'Hostname' "$(hostname)" 'Healthy' ''
add_row 'Operating system' "$(. /etc/os-release && echo "$PRETTY_NAME")" 'Healthy' ''
mem_pct="$(free | awk '/Mem:/ { if ($2==0) print 0; else printf "%.1f", ($7/$2)*100 }')"
mem_status=$(awk -v p="$mem_pct" 'BEGIN{if(p<10)print "Critical";else if(p<20)print "Warning";else print "Healthy"}')
add_row 'Memory available' "${mem_pct}%" "$mem_status" 'Available memory percentage'
root_pct="$(df -P / | awk 'NR==2 {gsub("%","",$5); print 100-$5}')"
disk_status=$(awk -v p="$root_pct" 'BEGIN{if(p<10)print "Critical";else if(p<20)print "Warning";else print "Healthy"}')
add_row 'Root disk free space' "${root_pct}%" "$disk_status" 'Free space on /'
add_row 'System uptime' "$(uptime -p)" 'Healthy' ''
if command -v ip >/dev/null 2>&1; then network_addresses="$(ip -brief address | tr '\n' ';')"; network_addresses="${network_addresses%;}"; add_row 'Network addresses' "$network_addresses" 'Healthy' ''; else add_row 'Network addresses' 'ip command unavailable' 'Unknown' ''; fi
if getent hosts www.microsoft.com >/dev/null 2>&1; then add_row 'DNS resolution' 'Successful' 'Healthy' ''; else add_row 'DNS resolution' 'Failed' 'Critical' ''; fi

if [[ "$FORMAT" == terminal ]]; then
  printf '%-28s | %-24s | %-9s | %s\n' 'CHECK' 'VALUE' 'STATUS' 'NOTE'
  printf '%s\n' '--------------------------------------------------------------------------------'
  printf '%s\n' "${rows[@]}" | while IFS='|' read -r check value status note; do printf '%-28s | %-24s | %-9s | %s\n' "$check" "$value" "$status" "$note"; done
else
  [[ -n "$OUTPUT" ]] || { echo '--output is required with --format html' >&2; exit 2; }
  mkdir -p "$(dirname "$OUTPUT")"
  { printf '<!doctype html><html><head><meta charset="utf-8"><title>Linux Health Report</title><style>body{font-family:Arial;margin:2rem;color:#17202a}table{border-collapse:collapse;width:100%%}th,td{border:1px solid #d5d8dc;padding:.6rem;text-align:left}th{background:#17202a;color:white}</style></head><body><h1>Linux Health Report</h1><p>Generated: %s</p><table><tr><th>Check</th><th>Value</th><th>Status</th><th>Note</th></tr>' "$(date -Is)"; for row in "${rows[@]}"; do IFS='|' read -r check value status note <<< "$row"; printf '<tr><td>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>' "$check" "$value" "$status" "$note"; done; printf '</table></body></html>\n'; } > "$OUTPUT"
fi
