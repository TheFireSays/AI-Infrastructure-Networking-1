#!/usr/bin/env bash
# Prints one table of every switch port in the fabric: what it connects to,
# packets in and out, and drops. Use it the way you would use counters on a
# real fabric: clear them, run traffic, read them, find the busy or dropping port.
#
#   make counters          read the counters
#   make counters-clear    set them all to zero
#
# RX_PKTS and TX_PKTS come from SONiC ("show interfaces counters").
# DROPS comes from the Linux queue that plays the port's transmit side in this
# virtual switch: packets thrown away because the queue was full, or because
# the link was set to lose them. A real switch shows the first as TX_DRP and
# the second as errors (FCS/CRC) on the port at the far end.
# SONiC refreshes its counters every few seconds, so wait a moment after traffic.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); cd "$here/.."
source "$here/hosts.sh"
need_fabric

if [ "${1:-}" = clear ]; then
  for s in "${SWITCHES[@]}"; do docker exec "$LAB-$s" sonic-clear counters >/dev/null 2>&1; done
  # netem keeps its own totals; setting the same qdisc again zeroes them.
  for l in "${LINKS_ORDER[@]}"; do for end in ${LINKS[$l]}; do
    node=${end%%:*}; ifc=${end#*:}
    q=$(docker exec "$LAB-$node" tc qdisc show dev "$ifc" 2>/dev/null | grep netem | sed 's/^qdisc netem [0-9a-f]*: root refcnt [0-9]* //')
    [ -n "$q" ] && docker exec "$LAB-$node" sh -c "tc qdisc del dev $ifc root && tc qdisc add dev $ifc root netem $q" >/dev/null 2>&1
  done; done
  echo "Counters cleared on ${SWITCHES[*]}."
  exit 0
fi

sleep 2   # let SONiC's counter poll catch up
printf '%-7s %-11s %-8s %12s %12s %8s\n' SWITCH PORT PEER RX_PKTS TX_PKTS DROPS
for s in "${SWITCHES[@]}"; do
  docker exec "$LAB-$s" show interfaces counters 2>/dev/null |
    awk '$2 == "U" { gsub(",", "", $3); gsub(",", "", $9); print $1, $3, $9 }' |
  while read -r port rx tx; do
    peer=${PEER[$s:$port]:-?}
    d=$(qdisc_drops "$s" "$(eth_of "$port")")
    printf '%-7s %-11s %-8s %12s %12s %8s\n' "$s" "$port" "$peer" "$rx" "$tx" "$d"
  done
done
