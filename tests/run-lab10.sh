#!/usr/bin/env bash
# Tests lab 10 (capstone) tools on the finished fabric: the fabric signs off,
# then each of the five tickets breaks it, make grade fails, the fix the
# hints point to repairs it, and make grade passes again.
# (Building from blank switches is lab 01, tested by its own job.)
here="$(cd "$(dirname "$0")" && pwd)"; cd "$here/.." || exit 1
out_dir=/tmp/lab10; source tests/lib-readme.sh
source scripts/hosts.sh
say "# Lab 10 test" ""
sh_on() { docker exec "$LAB-$1" bash -c "$2" < /dev/null 2>&1; }
grade() { STRICT=1 bash scripts/grade.sh > "$out_dir/g.txt" 2>&1; local r=$?; say '```'; cat "$out_dir/g.txt"; say '```' ""; return $r; }

for s in leaf1 leaf2; do sh_on $s "sysctl -w net.ipv4.fib_multipath_hash_policy=1" >/dev/null; done
bash scripts/links.sh >/dev/null 2>&1; SPEED=200M bash scripts/links.sh > /dev/null
say "## Sign-off" ""
grade; check "[ $? = 0 ]" "fresh fabric with 5-tuple hash passes make grade STRICT=1"
say '```'; TICKET=list bash scripts/break.sh; say '```' ""

fix() {
  case $1 in
    1) printf 'configure terminal\nrouter bgp 65102\n neighbor 10.0.1.2 remote-as 65100\nend\n' | docker exec -i "$LAB-leaf2" vtysh >/dev/null ;;
    2) sh_on spine2 "config interface mtu Ethernet4 9100" ;;
    3) for l in "${LINKS_ORDER[@]}"; do set -- ${LINKS[$l]}
         docker exec "$LAB-${1%%:*}" tc qdisc show dev "${1#*:}" < /dev/null | grep -q loss && LOSS=0 LINK=$l bash scripts/links.sh >/dev/null
       done ;;
    4) for s in leaf1 leaf2; do sh_on $s "sysctl -w net.ipv4.fib_multipath_hash_policy=1"; done ;;
    5) sh_on spine1 "config interface startup Ethernet4" ;;
  esac
}
for t in 1 2 3 4 5; do
  say "## Ticket $t" "" '```'
  TICKET=$t bash scripts/break.sh; say '```' ""
  sleep 10
  WAIT=5 grade; r=$?
  check "[ $r != 0 ]" "ticket $t: make grade fails while broken"
  fix $t; sleep 5
  grade; r=$?
  check "[ $r = 0 ]" "ticket $t: make grade passes after the fix"
done
say '```'; bash scripts/allreduce.sh 2>&1 | tail -6; say '```'
finish "Lab 10"
