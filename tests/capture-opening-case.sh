#!/usr/bin/env bash
# Captures the real output used in Course 1's slow-job case (module 9, section 9.6):
# the same two-flow job run on a healthy fabric, then slowed by an ECMP hash
# collision, then slowed by a lossy uplink. Every link and BGP session is up
# in all three. Usage: bash tests/capture-opening-case.sh > results/opening-case.md
here="$(cd "$(dirname "$0")" && pwd)"; cd "$here/.." || exit 1
LAB=clab-fabric
sh() { echo; echo '```'; echo "\$ $*"; "$@" 2>&1; echo '```'; }
policy1() { for s in leaf1 leaf2; do docker exec $LAB-$s sysctl -qw net.ipv4.fib_multipath_hash_policy=1; done; }
# One run of the job; prints "E0 E4" = leaf1's TX packets to spine1 and spine2.
run_job() {
  make -s counters-clear >/dev/null
  make -s traffic PATTERN=split SIZE=200M > /tmp/oc-flows 2>&1
  make -s counters > /tmp/oc-counters 2>&1
  awk '$1=="leaf1" && $2=="Ethernet0" {a=$5} $1=="leaf1" && $2=="Ethernet4" {b=$5} END {print a+0, b+0}' /tmp/oc-counters
}
shape() { awk -v a="$1" -v b="$2" 'BEGIN { m=(a>b?a:b); n=(a>b?b:a); if (m==0) {print "none"; exit} r=n/m; print (r>0.6?"split":(r<0.15?"same":"mixed")) }'; }
keep() { # $1 = label
  echo; echo "### $1"; echo; echo '```'; echo '$ make traffic PATTERN=split SIZE=200M'; cat /tmp/oc-flows; echo '```'
  echo; echo '```'; echo '$ make counters'; cat /tmp/oc-counters; echo '```'
}
echo "# Course 1 opening case: captured output"; echo
echo "Captured on $(date -u +%Y-%m-%d) from a fresh fabric, $(git rev-parse --short HEAD)."
make -s up >/dev/null 2>&1
sh make check
sh make links SPEED=200M
policy1
got_split=""; got_same=""
for i in $(seq 1 12); do
  read -r a b < <(run_job); k=$(shape "$a" "$b")
  echo; echo "Run $i: leaf1 uplink TX packets $a and $b ($k)"
  if [ "$k" = split ] && [ -z "$got_split" ]; then keep "Healthy run (run $i)"; got_split=1; fi
  if [ "$k" = same ] && [ -z "$got_same" ]; then keep "Collision run (run $i)"; got_same=1; fi
  [ -n "$got_split" ] && [ -n "$got_same" ] && break
done
sh make pingmesh
echo; echo "## Lossy uplink: 3% loss on spine2-leaf1"
sh make links LOSS=3 SPEED=200M LINK=spine2-leaf1
for i in $(seq 1 12); do
  read -r a b < <(run_job); k=$(shape "$a" "$b")
  echo; echo "Lossy run $i: leaf1 uplink TX packets $a and $b ($k)"
  if [ "$k" = split ]; then keep "Lossy-link run (run $i)"; break; fi
done
sh make check
sh make pingmesh
exit 0
