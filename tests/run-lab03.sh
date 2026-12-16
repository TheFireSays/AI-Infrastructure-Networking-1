#!/usr/bin/env bash
# Tests lab 03 on the finished fabric: runs every tagged block in the lab's
# README in order, and checks the outputs the page promises.
# Writes Markdown. Exit code is 0 only if every promise held.
# Usage: bash tests/run-lab03.sh > report.md
here="$(cd "$(dirname "$0")" && pwd)"
top="$here/.."
readme="$top/labs/03-bfd/README.md"
fail=0
say() { printf '%s\n' "$@"; }
out_dir=/tmp/lab03; rm -rf "$out_dir"; mkdir -p "$out_dir"
cd "$top" || exit 1

# One line per step: node, mode, command (a vtysh block is one step, with
# its lines joined by \n).
python3 - "$readme" > "$out_dir/blocks" <<'PY'
import re, sys
text = open(sys.argv[1]).read()
for node, mode, body in re.findall(r"<!-- on: (\S+) (\S+) -->\n```\n(.*?)```", text, re.S):
    lines = [l for l in body.splitlines() if l.strip()]
    if mode == "vtysh":
        print(f"{node}\t{mode}\t" + "\\n".join(lines))
    else:
        for l in lines:
            print(f"{node}\t{mode}\t{l}")
PY

bgp_up() { docker exec clab-fabric-leaf1 vtysh -c 'show bgp summary json' 2>/dev/null | grep -o '"state":"Established"' | wc -l; }

say "# Lab 03 test" "" "Every tagged command from the README, in order." ""
i=0; losses=0; repairs=0
while IFS=$'\t' read -r node mode cmd; do
  i=$((i+1))
  if [ "$node" = codespace ]; then
    out="$(timeout 120 bash -c "$cmd" 2>&1)"; rc=$?
  elif [ "$mode" = vtysh ]; then
    out="$(printf '%b\n' "$cmd" | timeout 60 docker exec -i "clab-fabric-$node" vtysh 2>&1)"; rc=$?
  else
    out="$(timeout 60 docker exec "clab-fabric-$node" bash -c "$cmd" 2>&1)"; rc=$?
  fi
  printf '%s\n' "$out" > "$out_dir/$i.out"
  printf '%s\t%b\n' "$node" "$cmd" > "$out_dir/$i.cmd"
  say "### $i. on $node ($mode, exit $rc)" "" '```' "$(printf '%b' "$cmd")" '```' "" '```' "$out" '```' ""
  # The waits a student makes by reading and typing.
  case "$cmd" in
    *"clab-fabric-spine2 -i eth1 --loss 100") losses=$((losses+1)); [ $losses = 2 ] && sleep 4 ;;
    *"clab-fabric-spine2 -i eth1 --loss 0") repairs=$((repairs+1))
       if [ $repairs = 2 ]; then for t in $(seq 1 30); do [ "$(bgp_up)" -ge 2 ] && break; sleep 2; done; sleep 2; fi ;;
    "router bgp 65100\\n neighbor 10.0.2.1"*|*"neighbor 10.0.2.3 bfd strict hold-time 1"*) sleep 8 ;;
  esac
done < "$out_dir/blocks"

nth() { grep -l -F -- "$1" $(ls "$out_dir"/*.cmd | sort -V) | sed -n "${2}p"; }
expect_nth() { # command substring, which match, extended regex, description
  local f; f=$(nth "$1" "$2")
  if [ -z "$f" ]; then say "- FAIL: no command #$2 matching \`$1\`"; fail=1; return; fi
  if grep -q -E -- "$3" "${f%.cmd}.out"; then say "- PASS: $4"; else say "- FAIL: $4 (looked for /$3/)"; fail=1; fi
}
expect_not_nth() {
  local f; f=$(nth "$1" "$2")
  if [ -z "$f" ]; then say "- FAIL: no command #$2 matching \`$1\`"; fail=1; return; fi
  if grep -q -E -- "$3" "${f%.cmd}.out"; then say "- FAIL: $4 (found /$3/)"; fail=1; else say "- PASS: $4"; fi
}
count_nth() { # command substring, which match, regex, wanted count, description
  local f n; f=$(nth "$1" "$2")
  n=$(grep -c -E -- "$3" "${f%.cmd}.out" 2>/dev/null)
  if [ "$n" = "$4" ]; then say "- PASS: $5"; else say "- FAIL: $5 (counted $n, wanted $4)"; fail=1; fi
}
state_words='^10\.0\.2\.0 .*(Active|Connect|Idle|OpenSent|OpenConfirm|never)'

say "## Promises" ""
expect_not_nth "make pingmesh" 1 "lost|/3" "healthy fabric: every pair ok"
expect_nth "make pingmesh" 2 "lost" "gray failure: some pairs lost"
expect_nth "make pingmesh" 2 "^gpu1 +- +ok" "gray failure: gpu1 to gpu2 still ok"
expect_nth "show interfaces status Ethernet4" 1 "up +up" "leaf1 Ethernet4 still up/up during the gray failure"
expect_not_nth "show bgp summary" 1 "$state_words" "BGP to spine2 still Established during the gray failure"
count_nth "show ip route 10.10.3.0/24" 1 "via Ethernet" 2 "route still has two next hops during the gray failure"
expect_nth "grep -i 'hold time'" 1 "[Hh]old time is 180" "hold time is 180 seconds"
expect_nth "ps -eo args" 1 "bgpd" "bgpd is running"
expect_not_nth "ps -eo args" 1 "bfdd" "bfdd isn't running before the lab starts it"
count_nth "show bfd peers brief" 1 "10\.0\.[12]\.0 .* up" 2 "two BFD sessions up on leaf1"
expect_nth "grep -A3 'BFD:'" 1 "Detect Multiplier: 3" "BGP neighbor shows the BFD profile timers"
expect_nth "show bfd peers brief" 2 "10\.0\.2\.0 .* down" "BFD to spine2 down after the break"
expect_nth "show bgp summary" 2 "$state_words" "BGP to spine2 dropped after the break"
count_nth "show ip route 10.10.3.0/24" 2 "via Ethernet" 1 "route down to one next hop after the break"
expect_nth "show ip route 10.10.3.0/24" 2 "via Ethernet0" "the remaining next hop is through spine1"
expect_not_nth "make pingmesh" 3 "lost|/3" "with BFD: every pair ok while the link is still broken"
count_nth "show bfd peers brief" 3 "10\.0\.[12]\.0 .* up" 2 "after repair: both BFD sessions up"
expect_not_nth "show bgp summary" 3 "$state_words" "after repair: BGP to spine2 Established"
count_nth "show ip route 10.10.3.0/24" 3 "via Ethernet" 2 "after repair: two next hops again"

say "" "## Fabric check after the lab" "" '```'
bash scripts/fabric-check.sh > "$out_dir/check.txt" 2>&1 || fail=1
cat "$out_dir/check.txt"; say '```' ""
if [ "$fail" = 0 ]; then say "Lab 03 behaved as written."; else say "Lab 03 did NOT behave as written."; fi
exit "$fail"
