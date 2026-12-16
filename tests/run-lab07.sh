#!/usr/bin/env bash
# Tests lab 07 (load balancing) on the finished fabric.
here="$(cd "$(dirname "$0")" && pwd)"; cd "$here/.." || exit 1
out_dir=/tmp/lab07; source tests/lib-readme.sh
say "# Lab 07 test" ""
run_blocks labs/07-load-balancing/README.md
say "## Promises" ""
expect_nth "make links SPEED=200M" 1 "leaf2-gpu4 .*200Mbit" "links table shows 200 Mbit/s"
expect_nth "PATTERN=alltoall" 1 "Slowest flow" "all-to-all finished"
c1=$(outx "make counters" 1)
a=$(ctr_tx "$c1" leaf1 Ethernet0); b=$(ctr_tx "$c1" leaf1 Ethernet4)
check "[ $(( a + b )) -gt 10000 ]" "leaf1 uplinks carried the all-to-all (Ethernet0 $a, Ethernet4 $b)"
f=$(out_of "PATTERN=alltoall" 2)
x=$(awk '$1=="gpu1" && $2=="gpu2" {print $5}' "$f"); y=$(awk '$1=="gpu1" && $2=="gpu3" {print $5}' "$f")
check "awk -v x=$x -v y=$y 'BEGIN{exit !(y < x * 0.8)}'" "2:1 uplinks: cross-leaf flow slower than local (gpu1>gpu2 $x, gpu1>gpu3 $y Mbit/s)"
up() { local f=$1; echo $(( $(ctr_tx $f leaf1 Ethernet0) + $(ctr_tx $f leaf1 Ethernet4) + $(ctr_tx $f leaf2 Ethernet0) + $(ctr_tx $f leaf2 Ethernet4) )); }
r1=$(up "$(outx "make counters" 2)"); r2=$(up "$(outx "make counters" 3)")
check "[ $(( r2 * 10 )) -ge $(( r1 * 17 )) ] && [ $(( r2 * 10 )) -le $(( r1 * 23 )) ]" "interleaved ring put about twice the packets on the uplinks ($r1 vs $r2)"
expect_nth "make allreduce" 1 "busbw" "all-reduce printed busbw"
finish "Lab 07"
