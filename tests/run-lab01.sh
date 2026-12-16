#!/usr/bin/env bash
# Tests lab 01 the way a student does it, on a fabric built with blank switches
# (LAB_MODE=blank). Runs the tagged blocks in the lab's README on leaf1, then the
# answer-key configs on the other three switches, and expects make check to pass.
# Writes a Markdown report. Exit code is 0 only if every step behaved as the lab says.
# Usage: bash tests/run-lab01.sh > report.md
here="$(cd "$(dirname "$0")" && pwd)"
readme="$here/../labs/01-build-the-fabric/README.md"
fail=0
say() { printf '%s\n' "$@"; }
run() { # node command...
  local node="$1"; shift
  timeout 60 docker exec "clab-fabric-$node" bash -c "$*" 2>&1
}

say "# Lab 01 test" ""

say "## Before: make check on blank switches (should fail)" "" '```'
WAIT=15 bash "$here/../scripts/fabric-check.sh"; rc=$?
say '```' ""
if [ "$rc" -eq 0 ]; then say "**Unexpected:** checks passed on blank switches." ""; fail=1; fi

say "## Before: leaf1 ports and addresses" "" '```'
run leaf1 'show interfaces status; show ip interfaces'
say '```' ""

# Pull the tagged blocks out of the README: a line <!-- on: NODE MODE -->,
# then a fenced block. MODE is shell (one command per line) or vtysh (fed to vtysh).
python3 - "$readme" > /tmp/lab01-blocks <<'PY'
import re, sys
text = open(sys.argv[1]).read()
for node, mode, body in re.findall(r"<!-- on: (\S+) (\S+) -->\n```\n(.*?)```", text, re.S):
    print(f"@@ {node} {mode}")
    print(body, end="")
PY

say "## The README's blocks, run on leaf1" ""
node=""; mode=""; vty=""
flush_vtysh() {
  [ -n "$vty" ] || return
  say "### vtysh on $node" "" '```'
  printf '%s' "$vty" | timeout 60 docker exec -i "clab-fabric-$node" vtysh 2>&1; local r=$?
  say '```' "exit code: $r" ""
  [ "$r" -eq 0 ] || fail=1
  vty=""
}
while IFS= read -r line; do
  case "$line" in
    "@@ "*) flush_vtysh; set -- $line; node="$2"; mode="$3"; continue ;;
  esac
  if [ "$mode" = vtysh ]; then vty="$vty$line"$'\n'; continue; fi
  [ -n "$line" ] || continue
  out="$(run "$node" "$line")"; r=$?
  say "### \`$line\` on $node" "" "exit code: $r" "" '```' "$out" '```' ""
  [ "$r" -eq 0 ] || fail=1
done < /tmp/lab01-blocks
flush_vtysh

say "## Part 2 checks on leaf1" "" '```'
run leaf1 'show ip interfaces; show interfaces status'
say '```' ""
say "### ping gpu1 (should work)" "" '```'
run leaf1 'ping -c 3 -W 2 10.10.1.11'; r=$?
say '```' ""
[ "$r" -eq 0 ] || { say "**Unexpected:** leaf1 can't reach gpu1." ""; fail=1; }
say "### ping spine1 (should fail, spine1 is still blank)" "" '```'
run leaf1 'ping -c 3 -W 2 10.0.1.0'; r=$?
say '```' ""
[ "$r" -ne 0 ] || { say "**Unexpected:** leaf1 reached a blank spine1." ""; fail=1; }
say "### BGP before the spines are configured" "" '```'
run leaf1 "vtysh -c 'show bgp summary'"
say '```' ""

say "## The other three switches, from the answer key" ""
for n in spine1 spine2 leaf2; do
  say "### $n" "" '```'
  timeout 180 docker exec -e LAB_MODE=full "clab-fabric-$n" bash /configs/$n.sh 2>&1 | tail -5
  say '```' ""
done

say "## spine1 route to gpu1's subnet" "" '```'
sleep 15
run spine1 "vtysh -c 'show ip route 10.10.1.0/24'"
say '```' ""

say "## After: make check (should pass)" "" '```'
bash "$here/../scripts/fabric-check.sh"; rc=$?
say '```' ""
[ "$rc" -eq 0 ] || fail=1

if [ "$fail" -eq 0 ]; then say "Lab 01 behaved as written."; else say "Lab 01 did NOT behave as written. See above."; fi
exit "$fail"
