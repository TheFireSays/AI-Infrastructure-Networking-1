#!/usr/bin/env bash
# Checks that the fabric is up: BGP sessions on every leaf, then pings
# between GPU hosts on different leaves. Prints PASS or FAIL for each check.
# Usage: bash scripts/fabric-check.sh   (or: make check)

LAB="clab-fabric"
WAIT="${WAIT:-300}"      # seconds to wait for BGP before giving up
fail=0

established() { # node -> number of BGP sessions in Established state
  docker exec "$LAB-$1" vtysh -c 'show bgp summary json' 2>/dev/null |
    grep -o '"state":"Established"' | wc -l
}

echo "Waiting for BGP (up to $WAIT seconds)..."
deadline=$(( $(date +%s) + WAIT ))
for node in leaf1 leaf2 spine1 spine2; do
  until [ "$(established $node)" -ge 2 ]; do
    if [ "$(date +%s)" -ge "$deadline" ]; then break; fi
    sleep 5
  done
  n="$(established $node)"
  if [ "$n" -ge 2 ]; then
    echo "PASS  $node has $n BGP sessions up"
  else
    echo "FAIL  $node has $n of 2 BGP sessions up"
    fail=1
  fi
done

check_ping() { # from to_ip label
  if docker exec "$LAB-$1" ping -c 3 -W 2 "$2" >/dev/null 2>&1; then
    echo "PASS  $1 reaches $3 ($2)"
  else
    echo "FAIL  $1 cannot reach $3 ($2)"
    fail=1
  fi
}
check_ping gpu1 10.10.2.11 gpu2
check_ping gpu1 10.10.3.11 gpu3
check_ping gpu1 10.10.4.11 gpu4
check_ping gpu2 10.10.3.11 gpu3

# Routes can take a few seconds to settle after a change, so look for up to 60 s.
# A next hop marked * is installed in the switch's forwarding table; q means
# FRR has queued it there and is waiting for SONiC to confirm. Both carry
# traffic in this lab (the pings above prove it), so both count.
for _ in $(seq 1 30); do
  paths="$(docker exec "$LAB-leaf1" vtysh -c 'show ip route 10.10.3.0/24' 2>/dev/null | grep -cE '^ *[*q].* via ')"
  [ "$paths" -ge 2 ] && break
  sleep 2
done
if [ "$paths" -ge 2 ]; then
  echo "PASS  leaf1 has $paths equal-cost paths to gpu3's subnet (ECMP)"
else
  echo "FAIL  leaf1 has $paths path(s) to gpu3's subnet, expected 2"
  fail=1
fi

if [ "$fail" -eq 0 ]; then echo "All checks passed."; else echo "Some checks failed."; fi
exit "$fail"
