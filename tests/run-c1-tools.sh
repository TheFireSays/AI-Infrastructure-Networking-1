#!/usr/bin/env bash
# Tests the Course 1 traffic tools the way modules 0 to 4 use them:
# make links, traffic (every pattern), allreduce, counters, pingmesh.
here="$(cd "$(dirname "$0")" && pwd)"; cd "$here/.." || exit 1
out_dir=/tmp/c1tools; source tests/lib-readme.sh
say "# Course 1 tools test" ""
i=0
r() { i=$((i+1)); run_one "$i" codespace shell "$1"; }
r "make links"
r "make links SPEED=200M"
r "make pingmesh"
r "make pingmesh COUNT=100"
r "make counters-clear"
r "make traffic PATTERN=pair FROM=gpu1 TO=gpu3 SIZE=50M"
r "make counters"
r "make traffic PATTERN=ring SIZE=50M"
r "make traffic PATTERN=pipeline SIZE=50M"
r "make traffic PATTERN=alltoall SIZE=60M"
r "make traffic PATTERN=incast SIZE=30M"
r "make traffic PATTERN=split SIZE=60M"
r "make allreduce SIZE=200M"
r "make links SPEED=50M LINK=leaf2-gpu3"
r "make allreduce SIZE=200M"
r "make links SPEED=200M"
r "make links DELAY=5ms LINK=leaf1-gpu1"
r "docker exec clab-fabric-gpu1 ping -c 5 -q 10.10.2.11"
r "make links SPEED=off"
r "make links"
r "make traffic PATTERN=bogus"
say "## Promises" ""
expect_nth "make links SPEED=200M" 1 "spine1-leaf1 .*200Mbit" "links set to 200 Mbit/s"
expect_nth "make pingmesh" 1 "gpu4 +ok +ok +ok +-" "3-ping pingmesh all ok"
expect_nth "COUNT=100" 1 "Percent of 100 pings lost" "pingmesh COUNT prints loss percent"
p=$(out_of "PATTERN=pair" 1); s=$(awk '$1=="gpu1" && $2=="gpu3" {print $4}' "$p")
check "awk -v s=${s:-0} 'BEGIN{exit !(s >= 1.7 && s <= 3.5)}'" "50 MB at 200 Mbit/s takes about 2 s ($s s)"
c=$(outx "make counters" 1); a=$(ctr_tx "$c" leaf1 Ethernet0); b=$(ctr_tx "$c" leaf1 Ethernet4)
check "[ $(( a + b )) -gt 3000 ]" "counters show the pair flow on a leaf1 uplink ($a + $b)"
expect_nth "PATTERN=ring" 1 "gpu4 +gpu1" "ring has gpu4 to gpu1"
check "[ \$(grep -cE '^gpu[0-9] +gpu[0-9]' $(out_of 'PATTERN=alltoall' 1)) = 12 ]" "all-to-all has 12 flows"
check "[ \$(grep -cE '^gpu[0-9] +gpu3 ' $(out_of 'PATTERN=incast' 1)) = 3 ]" "incast has 3 flows into gpu3"
check "[ \$(grep -cE '^gpu[12] +gpu[34] +30.0 ' $(out_of 'PATTERN=split' 1)) = 2 ]" "split sends half each from gpu1 and gpu2"
expect_nth "PATTERN=pipeline" 1 "gpu3 +gpu4" "pipeline ends gpu3 to gpu4"
a1=$(outx "make allreduce SIZE=200M" 1); a2=$(outx "make allreduce SIZE=200M" 2)
check "[ \$(grep -cE '^[1-6] +(reduce-scatter|all-gather)' $a1) = 6 ]" "all-reduce runs 6 rounds"
t1=$(total_of "$a1"); t2=$(total_of "$a2")
check "awk -v t=$t1 'BEGIN{exit !(t >= 11 && t <= 34)}'" "all-reduce of 200 MB at 200 Mbit/s takes about 12 to 30 s ($t1 s)"
check "awk -v a=$t1 -v b=$t2 'BEGIN{exit !(b > a * 2.2)}'" "one 50 Mbit/s link slows the whole ring ($t1 s to $t2 s)"
expect_nth "make allreduce" 2 "gpu2 to gpu3" "slowest hop is the one into gpu3"
expect_nth "ping -c 5" 1 "rtt min/avg/max/mdev = 1[0-9]\." "5 ms each way on one link adds about 10 ms round trip"
check "grep -qE 'leaf1-gpu1 +leaf1:eth3 +gpu1:eth1 +- ' $(outx 'make links' 2)" "SPEED=off clears the links"
expect_nth "PATTERN=bogus" 1 "Unknown PATTERN" "bad pattern gives a clear message"
finish "Course 1 tools"
