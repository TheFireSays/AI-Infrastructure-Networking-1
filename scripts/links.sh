#!/usr/bin/env bash
# Sets the speed of the fabric's links, or makes one link lossy or slow.
# The virtual links in this lab have no real speed: they run as fast as the
# Codespace's CPU can copy packets. Setting a speed makes timings repeatable
# and lets you build an oversubscribed or broken link on purpose.
#
#   make links SPEED=200M                 every link at 200 Mbit/s (the speed the labs use)
#   make links SPEED=50M LINK=leaf2-gpu3  just one link
#   make links LOSS=2 LINK=spine1-leaf2   2% of packets lost both ways (a "gray" link)
#   make links DELAY=5ms LINK=leaf1-gpu1  add one-way delay
#   make links QUEUE=100 LINK=leaf2-gpu3  a short buffer: 100 packets on that port (default 10000)
#   make links SPEED=off                  back to unshaped, no loss, no delay
#   make links                            show what is set now
#
# Under the hood this is Linux netem, set on both ends of each link, because
# netem only acts on packets leaving an interface.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); cd "$here/.."
source "$here/hosts.sh"
need_fabric

SPEED=${SPEED:-}; LOSS=${LOSS:-}; DELAY=${DELAY:-}; QUEUE=${QUEUE:-}; WHICH=${LINK:-all}
if [ "$WHICH" = all ]; then sel=("${LINKS_ORDER[@]}"); else
  [ -n "${LINKS[$WHICH]:-}" ] || { echo "Unknown LINK '$WHICH'. Links are: ${LINKS_ORDER[*]}"; exit 1; }
  sel=("$WHICH")
fi

show() {
  printf '%-14s %-12s %-12s %-8s %-6s %-6s\n' LINK END-A END-B SPEED LOSS QUEUE
  for l in "${LINKS_ORDER[@]}"; do
    set -- ${LINKS[$l]}
    local a=$1 node=${1%%:*} ifc=${1#*:}
    local q; q=$(docker exec "$LAB-$node" tc qdisc show dev "$ifc" 2>/dev/null | grep netem)
    local rate=- loss=- lim=-
    [ -n "$q" ] && { rate=$(sed -n 's/.*rate \([^ ]*\).*/\1/p' <<<"$q"); loss=$(sed -n 's/.* loss \([^ ]*\).*/\1/p' <<<"$q"); lim=$(sed -n 's/.* limit \([0-9]*\).*/\1/p' <<<"$q"); }
    printf '%-14s %-12s %-12s %-8s %-6s %-6s\n' "$l" "$1" "$2" "${rate:--}" "${loss:--}" "${lim:--}"
  done
}

if [ -z "$SPEED$LOSS$DELAY$QUEUE" ]; then show; exit 0; fi

kbit=""
if [ -n "$SPEED" ] && [ "$SPEED" != off ]; then
  b=$(to_bytes "$SPEED")       # 200M -> 200000000 (bits here)
  kbit=$(( b / 1000 ))
  [ "$kbit" -ge 1000 ] || { echo "SPEED is too low. Use something like 50M or 200M."; exit 1; }
fi

for l in "${sel[@]}"; do
  for end in ${LINKS[$l]}; do
    node=${end%%:*}; ifc=${end#*:}
    if [ "$SPEED" = off ] && [ -z "$LOSS$DELAY$QUEUE" ]; then
      $SUDO containerlab tools netem reset -n "$LAB-$node" -i "$ifc" >/dev/null 2>&1
      continue
    fi
    args=()
    [ -n "$kbit" ] && args+=(--rate "$kbit")
    [ -n "$LOSS" ] && args+=(--loss "$LOSS")
    [ -n "$DELAY" ] && args+=(--delay "$DELAY")
    # Keep what is already set on the port unless it is asked to change.
    cur=$(docker exec "$LAB-$node" tc qdisc show dev "$ifc" 2>/dev/null | grep netem)
    if [ -z "$SPEED" ]; then
      r=$(sed -n 's/.*rate \([0-9]*\)Mbit.*/\1/p' <<<"$cur"); [ -n "$r" ] && args+=(--rate $(( r * 1000 )))
    fi
    if [ -z "$LOSS" ]; then
      x=$(sed -n 's/.* loss \([0-9.]*\)%.*/\1/p' <<<"$cur"); [ -n "$x" ] && args+=(--loss "$x")
    fi
    lim=$QUEUE
    [ -z "$lim" ] && lim=$(sed -n 's/.* limit \([0-9]*\).*/\1/p' <<<"$cur")
    [ "${#args[@]}" -gt 0 ] || args+=(--delay 0ms)
    $SUDO containerlab tools netem set -n "$LAB-$node" -i "$ifc" "${args[@]}" >/dev/null 2>&1 ||
      { echo "Could not set $node $ifc"; exit 1; }
    # containerlab can't set the queue length, so change it with tc directly.
    if [ -n "$QUEUE" ] || { [ -n "$lim" ] && [ "$lim" != 10000 ]; }; then
      q=$(docker exec "$LAB-$node" tc qdisc show dev "$ifc" | grep netem | sed 's/^qdisc netem [0-9a-f]*: root refcnt [0-9]* //; s/limit [0-9]* //')
      docker exec "$LAB-$node" sh -c "tc qdisc change dev $ifc root netem limit $lim $q" >/dev/null 2>&1 ||
        { echo "Could not set the queue on $node $ifc"; exit 1; }
    fi
  done
done
show
