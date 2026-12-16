#!/usr/bin/env bash
# Tests lab 08 (incast) on the finished fabric.
here="$(cd "$(dirname "$0")" && pwd)"; cd "$here/.." || exit 1
out_dir=/tmp/lab08; source tests/lib-readme.sh
say "# Lab 08 test" ""
run_blocks labs/08-incast/README.md
say "## Promises" ""
t1=$(out_of "PATTERN=incast" 1); t2=$(out_of "PATTERN=incast" 2)
c1=$(outx "make counters" 1); c2=$(outx "make counters" 2)
tt=$(total_of "$t1")
check "awk -v t=${tt:-0} 'BEGIN{exit !(t >= 5 && t <= 10)}'" "deep queue: incast took about 6 s (took $tt s)"
d1=$(ctr_drops "$c1" leaf2 Ethernet8)
check "[ \"${d1:-x}\" = 0 ]" "deep queue: no drops at leaf2 Ethernet8 ($d1)"
x1=$(ctr_tx "$c1" leaf2 Ethernet8); x0=$(ctr_tx "$c1" leaf1 Ethernet8)
check "[ ${x1:-0} -gt ${x0:-0} ]" "leaf2 Ethernet8 sent more than leaf1 Ethernet8 ($x1 vs $x0)"
expect_nth "QUEUE=100 LINK=leaf2-gpu3" 1 "leaf2-gpu3 .* 100 " "links table shows a 100-packet queue"
d2=$(ctr_drops "$c2" leaf2 Ethernet8)
check "[ ${d2:-0} -gt 0 ]" "short queue: drops at leaf2 Ethernet8 ($d2)"
r2=$(retrans_of "$t2")
check "[ ${r2:-0} -gt 0 ]" "short queue: senders retransmitted ($r2)"
sd=0; for s in spine1 spine2; do for p in Ethernet0 Ethernet4; do sd=$(( sd + $(ctr_drops "$c2" $s $p) )); done; done
check "[ $sd = 0 ]" "no drops on the spines ($sd)"
tt2=$(total_of "$t2")
check "awk -v t=${tt2:-0} 'BEGIN{exit !(t >= 5 && t <= 12)}'" "short queue: incast still about 6 s (took $tt2 s)"
expect_nth "QUEUE=10000 LINK=leaf2-gpu3" 1 "leaf2-gpu3 .*10000" "queue back to 10000"
finish "Lab 08"
