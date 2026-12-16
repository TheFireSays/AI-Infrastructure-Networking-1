#!/usr/bin/env bash
# Checks the fabric the way an operator signs off a change: every check must
# pass. Run it after you fix a ticket from "make break", and at the end of
# the capstone.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); cd "$here/.."
source "$here/hosts.sh"
need_fabric
fail=0
ticket=$(cat results/.ticket 2>/dev/null)
c2=0
pass() { echo "PASS  $*"; }
bad()  { echo "FAIL  $*"; fail=1; }

# 1. Every switch has both BGP sessions up. A session you just fixed can take
#    a minute to come back, so wait for it.
est() { docker exec "$LAB-$1" vtysh -c 'show bgp summary json' 2>/dev/null | grep -o '"state":"Established"' | wc -l; }
for _ in $(seq 1 ${WAIT:-45}); do
  ok=1; for s in "${SWITCHES[@]}"; do [ "$(est $s)" -ge 2 ] || ok=0; done
  [ $ok = 1 ] && break; sleep 2
done
for s in "${SWITCHES[@]}"; do
  n=$(est "$s")
  [ "$n" -ge 2 ] && pass "$s: $n BGP sessions up" || bad "$s: $n of 2 BGP sessions up"
done

# 2. Every fabric port is up.
f2=0
for s in "${SWITCHES[@]}"; do
  down=$(docker exec "$LAB-$s" show interfaces status 2>/dev/null |
         awk '$1 ~ /^Ethernet/ && ($8 == "down" || $9 == "down") { print $1 }')
  for p in $down; do [ -n "${PEER[$s:$p]:-}" ] && { bad "$s $p (to ${PEER[$s:$p]}) is down"; f2=1; }; done
done
[ "$f2" = 0 ] && pass "every fabric port is up"

# 3. Jumbo frames fit everywhere: both ends of a switch-to-switch link agree,
#    and every switch port facing a host is at least as big as the host's.
mtu_of() { # node ethN -> MTU of the port (a switch's Ethernet port, a host's eth1)
  case $1 in
    spine*|leaf*) docker exec "$LAB-$1" cat "/sys/class/net/Ethernet$(( (${2#eth} - 1) * 4 ))/mtu" 2>/dev/null ;;
    *) docker exec "$LAB-$1" cat "/sys/class/net/$2/mtu" 2>/dev/null ;;
  esac
}
f3=0
for l in "${LINKS_ORDER[@]}"; do
  set -- ${LINKS[$l]}
  a=$(mtu_of "${1%%:*}" "${1#*:}"); b=$(mtu_of "${2%%:*}" "${2#*:}")
  case $2 in
    gpu*) if [ "${b:-0}" -lt 9000 ] || [ "${a:-0}" -lt "${b:-0}" ]; then bad "$l: switch port MTU $a, host MTU $b"; f3=1; fi ;;
    *)    if [ "$a" != "$b" ] || [ "${a:-0}" -lt 9000 ]; then bad "$l: MTU $a at ${1%%:*}, $b at ${2%%:*}"; f3=1; fi ;;
  esac
done
[ "$f3" = 0 ] && pass "jumbo frames fit on every link"

# 4. No link is losing packets on purpose, and pings don't lose any.
f4=0
for l in "${LINKS_ORDER[@]}"; do for e in ${LINKS[$l]}; do
  q=$(docker exec "$LAB-${e%%:*}" tc qdisc show dev "${e#*:}" 2>/dev/null | grep -o 'loss [0-9.]*%')
  [ -n "$q" ] && { bad "$l is set to lose packets ($q at ${e%%:*})"; f4=1; }
done; done
for s in gpu1 gpu2; do for d in gpu3 gpu4; do
  lost=$(docker exec "$LAB-$s" ping -c 100 -i 0.01 -W 1 -q "${IP[$d]}" 2>/dev/null | grep -o '[0-9.]*% packet loss' | cut -d% -f1)
  [ "${lost:-100}" = 0 ] || { bad "$s to $d lost ${lost:-100}% of 100 pings"; f4=1; }
done; done
[ "$f4" = 0 ] && pass "no lossy links, no lost pings between the racks"

# 5. Both leaves use both spines, and hash on the full 5-tuple.
for s in leaf1 leaf2; do
  other=10.10.3.0/24; [ $s = leaf2 ] && other=10.10.1.0/24
  n=$(docker exec "$LAB-$s" ip route show "$other" | grep -c nexthop)
  [ "$n" -ge 2 ] && pass "$s has $n paths to the other rack" || bad "$s has ${n} path(s) to the other rack, wants 2"
  h=$(docker exec "$LAB-$s" sysctl -n net.ipv4.fib_multipath_hash_policy 2>/dev/null)
  if [ "$h" = 1 ]; then pass "$s hashes on the 5-tuple"
  elif [ "$ticket" = 4 ] || [ "${STRICT:-}" = 1 ] || [ "$c2" = 1 ]; then bad "$s hashes on addresses only (policy $h); big flows will collide"
  else echo "NOTE  $s hashes on addresses only (policy $h). Fine for a lab, not for a job: see lab 04."; fi
done


echo
if [ "$fail" = 0 ]; then echo "All checks passed. Ticket closed."; rm -f results/.ticket; else echo "Some checks failed. Keep going."; fi
exit "$fail"
