#!/bin/sh
# netspeed.sh - live speed bars for one network port (nothing to install)
# Works on FriendlyWrt/OpenWrt, Raspberry Pi, Ubuntu and other Linux systems.
# Usage:  sh netspeed.sh PORT [SAMPLES]     e.g.  sh netspeed.sh eth0
# Press Ctrl+C to stop. It only reads counters; it changes nothing.
IF=$1; MAX=${2:-0}; D=/sys/class/net/$IF
if [ -z "$IF" ] || [ ! -d "$D" ]; then
  echo "Usage: sh netspeed.sh PORT"; echo "Ports: $(ls /sys/class/net | tr '\n' ' ')"; exit 1
fi
up() { cut -d' ' -f1 /proc/uptime | tr -d .; }          # hundredths of a second
bar() { # $1=Mb/s  $2=link speed  -> 40-character bar
  n=$(( $1 * 40 / $2 )); [ $n -gt 40 ] && n=40; s=""; i=0
  while [ $i -lt 40 ]; do [ $i -lt $n ] && s="$s#" || s="$s."; i=$((i+1)); done; echo "$s"
}
r0=$(cat $D/statistics/rx_bytes); t0=$(cat $D/statistics/tx_bytes); u0=$(up); c=0
while :; do
  sleep 1
  sp=$(cat $D/speed 2>/dev/null); { [ -z "$sp" ] || [ "$sp" -le 0 ]; } 2>/dev/null && sp=0
  r1=$(cat $D/statistics/rx_bytes); t1=$(cat $D/statistics/tx_bytes); u1=$(up)
  dt=$((u1-u0)); [ $dt -lt 1 ] && dt=1
  rx=$(( (r1-r0) * 8 / dt / 10000 )); tx=$(( (t1-t0) * 8 / dt / 10000 ))
  s=$sp; l="link ${sp} Mb/s"; [ $sp -eq 0 ] && { s=1000; l="link speed unknown"; }
  printf '%s  %s (%s)\n' "$(date +%T)" "$IF" "$l"
  printf '  IN  [%s] %5d Mb/s\n  OUT [%s] %5d Mb/s\n' "$(bar $rx $s)" $rx "$(bar $tx $s)" $tx
  r0=$r1; t0=$t1; u0=$u1; c=$((c+1)); [ $MAX -gt 0 ] && [ $c -ge $MAX ] && exit 0
done
