#!/usr/bin/env bash
# Lists which hosts answer on each segment, as seen from the machine running it.
# Run it once from every VLAN and compare the results with the firewall policy.
# Host discovery only, no port scan. Needs nmap; run as root for best results.
set -euo pipefail

declare -A segments=(
  [management]=198.51.100.0/27
  [trusted]=198.51.100.32/27
  [guest]=198.51.100.64/27
  [iot]=198.51.100.96/27
)

for name in management trusted guest iot; do
  echo "== ${name} (${segments[$name]})"
  nmap -sn -n "${segments[$name]}" -oG - | awk '/Status: Up/ {print "  " $2}'
done
