#!/usr/bin/env bash
# Tests lab 02 on the finished fabric: runs every tagged block in the lab's
# README in order, and checks the outputs the page promises.
# Writes Markdown. Exit code is 0 only if every promise held.
# Usage: bash tests/run-lab02.sh > report.md
here="$(cd "$(dirname "$0")" && pwd)"
readme="$here/../labs/02-mtu/README.md"
fail=0
say() { printf '%s\n' "$@"; }
out_dir=/tmp/lab02; rm -rf "$out_dir"; mkdir -p "$out_dir"

python3 - "$readme" > "$out_dir/blocks" <<'PY'
import re, sys
text = open(sys.argv[1]).read()
for node, mode, body in re.findall(r"<!-- on: (\S+) (\S+) -->\n```\n(.*?)```", text, re.S):
    for line in body.splitlines():
        if line.strip():
            print(f"{node}\t{line}")
PY

say "# Lab 02 test" "" "Every tagged command from the README, in order." ""
i=0
while IFS=$'\t' read -r node cmd; do
  i=$((i+1))
  out="$(timeout 60 docker exec "clab-fabric-$node" bash -c "$cmd" 2>&1)"; rc=$?
  printf '%s\n' "$out" > "$out_dir/$i.out"
  printf '%s\t%s\n' "$node" "$cmd" > "$out_dir/$i.cmd"
  say "### $i. \`$cmd\` on $node (exit $rc)" "" '```' "$out" '```' ""
  [ "$node" = leaf1 ] && [ "$cmd" = "config interface mtu Ethernet0 1500" ] && sleep 3
  [ "$node" = leaf2 ] && [ "$cmd" = "config interface mtu Ethernet8 1500" ] && sleep 3
done < "$out_dir/blocks"

# expect N(command substring) pattern description
expect() {
  local want="$1" pat="$2" what="$3" f
  f=$(grep -l -F -- "$want" $(ls "$out_dir"/*.cmd | sort -V) | head -1)
  if [ -z "$f" ]; then say "- FAIL: no command matching \`$want\`"; fail=1; return; fi
  if grep -q -E -- "$pat" "${f%.cmd}.out"; then say "- PASS: $what"; else say "- FAIL: $what (looked for /$pat/ after \`$want\`)"; fail=1; fi
}
expect_nth() { # like expect but the Nth command matching
  local want="$1" n="$2" pat="$3" what="$4" f
  f=$(grep -l -F -- "$want" $(ls "$out_dir"/*.cmd | sort -V) | sed -n "${n}p")
  if [ -z "$f" ]; then say "- FAIL: no command #$n matching \`$want\`"; fail=1; return; fi
  if grep -q -E -- "$pat" "${f%.cmd}.out"; then say "- PASS: $what"; else say "- FAIL: $what (looked for /$pat/)"; fail=1; fi
}

say "## Promises" ""
expect "ip link show eth1" "mtu 9000" "gpu1 has MTU 9000"
expect_nth "show interfaces status Ethernet0" 1 " 9100 " "leaf1 Ethernet0 shows 9100"
expect_nth "show interfaces status Ethernet8" 1 " 9100 " "leaf1 Ethernet8 shows 9100"
expect "-s 8972 10.10.3.11" " 0% packet loss" "8972-byte DF ping crosses the fabric"
expect "-s 8973" "message too long, mtu=9000" "8973 fails locally on gpu1"
expect_nth "show interfaces status Ethernet8" 2 " 1500 " "leaf2 Ethernet8 shows 1500"
expect_nth "-M do -s 8972 10.10.3.11" 2 "Frag needed and DF set \(mtu = 1500\)" "leaf2 sends frag needed"
expect_nth "-M do -s 8972 10.10.3.11" 2 "From 10\.0\.[12]\.3 " "frag needed comes from a leaf2 uplink address"
expect_nth "-M do -s 8972 10.10.3.11" 2 "message too long, mtu=1500" "later pings fail locally with mtu=1500"
expect "ip route get 10.10.3.11" "mtu 1500" "gpu1 caches path MTU 1500"
expect "tracepath -n 10.10.3.11" "pmtu 1500" "tracepath reports pmtu 1500"
expect "-M dont -s 8972" "bytes from 10\.10\.3\.11" "DF-clear jumbo ping gets replies"
expect "show bgp summary" "spine1" "BGP summary lists spine1"
f=$(grep -l -F "show bgp summary" "$out_dir"/*.cmd | head -1)
line=$(grep -E '^10\.0\.1\.0 ' "${f%.cmd}.out")
if [ -n "$line" ] && ! printf '%s' "$line" | grep -qE 'Active|Connect|Idle|Open|never'; then say "- PASS: BGP to spine1 still Established with the mismatch"; else say "- FAIL: BGP to spine1 not Established with the mismatch: $line"; fail=1; fi
expect "-s 1472 10.0.1.0" " 0% packet loss" "1472-byte ping leaf1 to spine1 works"
expect "-s 4000 10.0.1.1" "100% packet loss" "4000-byte ping spine1 to leaf1 silently lost"
f=$(grep -l -F -- "-s 4000 10.0.1.1" "$out_dir"/*.cmd | head -1)
if grep -qiE "frag|too long" "${f%.cmd}.out"; then say "- FAIL: spine1 got an error message, the page says it doesn't"; fail=1; else say "- PASS: spine1 gets no error message"; fi
expect_nth "show interfaces status Ethernet0" 2 " 1500 " "leaf1 Ethernet0 shows 1500 during the mismatch"
expect_nth "show interfaces status Ethernet0" 3 " 9100 " "spine1 Ethernet0 shows 9100"

say "" "## After: make check" "" '```'
bash "$here/../scripts/fabric-check.sh"; rc=$?
say '```' ""
[ "$rc" -eq 0 ] || { say "**make check failed after the lab.**"; fail=1; }

say "" "Extra, not promised: leaf1 counters during nothing in particular" '```'
timeout 30 docker exec clab-fabric-leaf1 bash -c 'show interfaces counters | head -4' 2>&1
say '```'

if [ "$fail" -eq 0 ]; then say "" "Lab 02 behaved as written."; else say "" "Lab 02 did NOT behave as written."; fi
exit $fail
