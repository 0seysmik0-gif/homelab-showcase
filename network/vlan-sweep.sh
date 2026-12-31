#!/usr/bin/env bash
# Lists which hosts answer on each segment, as seen from the machine running it.
# Run it once from every VLAN and compare the results with the firewall policy.
# Host discovery only, no port scan. Needs nmap; run as root for best results.
set -euo pipefail

declare -A segments=(
  [management]=192.168.110.0/24
  [trusted]=192.168.120.0/24
  [guest]=192.168.130.0/24
  [iot]=192.168.140.0/24
)

for name in management trusted guest iot; do
  echo "== ${name} (${segments[$name]})"
  nmap -sn -n "${segments[$name]}" -oG - | awk '/Status: Up/ {print "  " $2}'
done
