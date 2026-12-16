#!/usr/bin/env bash
# Breaks the fabric the way real fabrics break, then hands you a trouble
# ticket that says only what the users noticed. Your job: find the cause with
# the show commands, fix it on the switches, and run "make grade".
#
#   make break               a random ticket
#   make break TICKET=3      a chosen one (1 to 5)
#   make break TICKET=list   list the tickets by title only
#
# The answer is never printed. If you're stuck, the lab page has hints.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); cd "$here/.."
source "$here/hosts.sh"
need_fabric

titles=(
  ""
  "Jobs between the two racks got slower this morning"
  "Big transfers between some GPUs hang; small ones work"
  "All-reduce is much slower than yesterday and nothing is down"
  "One of leaf1's uplinks is full while the other is nearly idle"
  "leaf2 has only one way out"
)
T=${TICKET:-$(( (RANDOM % 5) + 1 ))}
if [ "$T" = list ]; then for i in 1 2 3 4 5; do echo "$i. ${titles[$i]}"; done; exit 0; fi
case $T in 1|2|3|4|5) ;; *) echo "TICKET must be 1 to 5, or list."; exit 1 ;; esac

vty() { docker exec -i "$LAB-$1" vtysh >/dev/null 2>&1; }
sh_on() { docker exec "$LAB-$1" bash -c "$2" >/dev/null 2>&1; }

case $T in
  1) # Wrong remote AS on one of leaf2's BGP sessions.
     printf 'configure terminal\nrouter bgp 65102\n neighbor 10.0.1.2 remote-as 65199\nend\n' | vty leaf2
     body="Since this morning, transfers between gpu1 and gpu3 or gpu4 take longer.
Nothing is reported down. Nobody admits to changing anything." ;;
  2) # One end of a fabric link at 1500 bytes.
     sh_on spine2 "config interface mtu Ethernet4 1500"
     body="Large transfers between some GPU pairs stall or crawl.
Ping works between every pair. Our MPI test with 9 KB messages hangs
for some pairs and not others." ;;
  3) # A link that silently loses a few percent of packets.
     # Pick an uplink that one of the ring's cross-rack hops really uses, so
     # the all-reduce feels it: gpu2 to gpu3 leaves leaf1, gpu4 to gpu1 leaves leaf2.
     if [ $(( RANDOM % 2 )) = 0 ]; then lf=leaf1; src=10.10.2.11; dst=10.10.3.11; in=Ethernet12
     else lf=leaf2; src=10.10.4.11; dst=10.10.1.11; in=Ethernet12; fi
     dev=$(docker exec "$LAB-$lf" ip route get "$dst" from "$src" iif "$in" 2>/dev/null | grep -o 'dev Ethernet[0-9]*' | head -1)
     case $dev in
       "dev Ethernet0") l=spine1-$lf ;;
       "dev Ethernet4") l=spine2-$lf ;;
       *) picks=(spine1-leaf1 spine1-leaf2 spine2-leaf1 spine2-leaf2); l=${picks[$(( RANDOM % 4 ))]} ;;
     esac
     for end in ${LINKS[$l]}; do
       node=${end%%:*}; ifc=${end#*:}
       cur=$(docker exec "$LAB-$node" tc qdisc show dev "$ifc" 2>/dev/null | sed -n 's/.*rate \([0-9]*\)Mbit.*/\1/p')
       args=(--loss 3); [ -n "$cur" ] && args+=(--rate $(( cur * 1000 )))
       $SUDO containerlab tools netem set -n "$LAB-$node" -i "$ifc" "${args[@]}" >/dev/null 2>&1
     done
     body="The nightly all-reduce test is much slower than last week.
Every link is up, every BGP session is up, make pingmesh is all ok." ;;
  4) # Hash on addresses only, so a few big flows pile onto one uplink.
     for s in leaf1 leaf2; do sh_on $s "sysctl -w net.ipv4.fib_multipath_hash_policy=0"; done
     body="Monitoring shows one of leaf1's uplinks near full during jobs and the
other almost idle. Both spines are healthy." ;;
  5) # A spine port shut.
     sh_on spine1 "config interface shutdown Ethernet4"
     body="leaf2 seems to have lost a path. Jobs still run, a bit slower." ;;
esac
mkdir -p results; echo "$T" > results/.ticket
echo "TICKET $T: ${titles[$T]}"
echo
echo "$body"
echo
echo "Find the cause, fix it on the switches, then run: make grade"
