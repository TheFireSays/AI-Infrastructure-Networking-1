#!/usr/bin/env bash
# Tests lab 09 (gray link) on the finished fabric. The lab's drain and repair
# steps depend on which link broke, so this test finds the link itself (from
# the netem settings) and does those steps the way the page says.
here="$(cd "$(dirname "$0")" && pwd)"; cd "$here/.." || exit 1
out_dir=/tmp/lab09; source tests/lib-readme.sh
source scripts/hosts.sh
say "# Lab 09 test" ""
bad_link=""; leaf=""; port=""
after_cmd() {
  # Block 10 is the first "make counters": the student has found the link. Drain it.
  if [ "$(cut -f2 "$out_dir/$1.cmd")" = "make counters" ] && [ -z "$bad_link" ]; then
    for l in spine1-leaf1 spine1-leaf2 spine2-leaf1 spine2-leaf2; do
      set -- ${LINKS[$l]}
      docker exec "$LAB-${2%%:*}" tc qdisc show dev "${2#*:}" < /dev/null | grep -q 'loss' && bad_link=$l
    done
    set -- ${LINKS[$bad_link]}
    leaf=${2%%:*}; n=${2#*:}; port="Ethernet$(( (${n#eth} - 1) * 4 ))"
    as=$([ "$leaf" = leaf1 ] && echo 65101 || echo 65102)
    nb="10.0.$([ "${bad_link%%-*}" = spine1 ] && echo 1 || echo 2).$([ "$leaf" = leaf1 ] && echo 0 || echo 2)"
    say "### Drain: $bad_link is lossy; shutting BGP to $nb and $leaf $port" ""
    docker exec "$LAB-$leaf" vtysh -c "configure terminal" -c "router bgp $as" -c "neighbor $nb shutdown" < /dev/null
    docker exec "$LAB-$leaf" config interface shutdown "$port" < /dev/null
    sleep 5
  fi
}
run_blocks labs/09-gray-link/README.md
say "### Repair: clear the loss, start the port" "" '```'
make links LOSS=0 LINK="$bad_link" 2>&1
docker exec "$LAB-$leaf" config interface startup "$port" < /dev/null
docker exec "$LAB-$leaf" vtysh -c "configure terminal" -c "router bgp $as" -c "no neighbor $nb shutdown" < /dev/null
sleep 20
COUNT=300 bash scripts/pingmesh.sh > "$out_dir/after-pm.txt" 2>&1; cat "$out_dir/after-pm.txt"
bash scripts/grade.sh > "$out_dir/grade.txt" 2>&1; g=$?; cat "$out_dir/grade.txt"
say '```' "" "## Promises" ""
b=$(outx "make allreduce SIZE=200M" 1); k=$(outx "make allreduce SIZE=200M" 2); d=$(outx "make allreduce SIZE=200M" 3)
tb=$(total_of "$b"); tk=$(total_of "$k"); td=$(total_of "$d")
rb=$(retrans_of "$b"); rk=$(retrans_of "$k"); rd=$(retrans_of "$d")
check "[ -n \"$bad_link\" ]" "a fabric link was made lossy ($bad_link)"
check "[ ${rb:-999} -le 300 ]" "baseline: retransmits low, tens not thousands ($rb)"
check "awk -v a=$tb -v b=$tk 'BEGIN{exit !(b > a * 1.2)}'" "lossy link slows the all-reduce ($tb s to $tk s)"
check "[ ${rk:-0} -gt 1000 ] && [ ${rk:-0} -gt $(( ${rb:-0} * 5 )) ]" "lossy link: retransmits climb into the thousands ($rb to $rk)"
expect_nth "make check" 1 "All checks passed" "make check passes with the lossy link"
p3=$(outx "make pingmesh" 1); check "[ \$(grep -oE 'lost|[0-9]/3' $p3 | wc -l) -le 2 ]" "3-ping pingmesh is all ok, or shows one or two misses"
p300=$(outx "make pingmesh COUNT=300" 1); check "grep -qE ' [1-9][0-9.]*%' $p300" "300-ping pingmesh shows loss on some pairs"
c=$(outx "make counters" 1); set -- ${LINKS[$bad_link]}
ds=$(ctr_drops "$c" "${1%%:*}" "Ethernet$(( (${1#*:eth} - 1) * 4 ))"); dl=$(ctr_drops "$c" "$leaf" "$port")
check "[ $(( ${ds:-0} + ${dl:-0} )) -gt 0 ]" "counters show drops on the lossy link (${1%%:*} $ds, $leaf $dl)"
check "awk -v a=$tb -v b=$td 'BEGIN{exit !(b < a * 1.5)}'" "drained: all-reduce back near baseline ($tb s, now $td s)"
check "[ ${rd:-999} -le 300 ]" "drained: retransmits back near baseline ($rd)"
check "! grep -qE ' [1-9][0-9.]*%' $out_dir/after-pm.txt" "repaired: 300-ping pingmesh clean"
check "[ $g = 0 ]" "repaired: make grade passes"
finish "Lab 09"
