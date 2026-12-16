#!/usr/bin/env bash
# Tests lab 04 on the finished fabric: runs every tagged block in the lab's
# README in order, and checks the outputs the page promises.
# Writes Markdown. Exit code is 0 only if every promise held.
# Usage: bash tests/run-lab04.sh > report.md
here="$(cd "$(dirname "$0")" && pwd)"
top="$here/.."
readme="$top/labs/04-ecmp/README.md"
fail=0
say() { printf '%s\n' "$@"; }
out_dir=/tmp/lab04; rm -rf "$out_dir"; mkdir -p "$out_dir"
cd "$top" || exit 1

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

say "# Lab 04 test" "" "Every tagged command from the README, in order." ""
i=0
while IFS=$'\t' read -r node mode cmd; do
  i=$((i+1))
  if [ "$node" = codespace ]; then
    out="$(timeout 120 bash -c "$cmd" 2>&1)"; rc=$?
  elif [ "$mode" = vtysh ]; then
    out="$(printf '%b\n' "$cmd" | timeout 60 docker exec -i "clab-fabric-$node" vtysh 2>&1)"; rc=$?
  else
    out="$(timeout 90 docker exec "clab-fabric-$node" bash -c "$cmd" 2>&1)"; rc=$?
  fi
  printf '%s\n' "$out" > "$out_dir/$i.out"
  printf '%s\t%b\n' "$node" "$cmd" > "$out_dir/$i.cmd"
  say "### $i. on $node ($mode, exit $rc)" "" '```' "$(printf '%b' "$cmd")" '```' "" '```' "$out" '```' ""
  # The waits a student makes by reading and typing. Port counters are
  # cached for a few seconds, so give them time after traffic stops.
  case "$cmd" in
    "sonic-clear counters") sleep 2 ;;
    iperf3\ -c*|for\ p\ in*) sleep 4 ;;
    *maximum-paths*) sleep 4 ;;
  esac
done < "$out_dir/blocks"

nth() { grep -l -F -- "$1" $(ls "$out_dir"/*.cmd | sort -V) | sed -n "${2}p"; }
expect_nth() { # command substring, which match, extended regex, description
  local f; f=$(nth "$1" "$2")
  if [ -z "$f" ]; then say "- FAIL: no command #$2 matching \`$1\`"; fail=1; return; fi
  if grep -q -E -- "$3" "${f%.cmd}.out"; then say "- PASS: $4"; else say "- FAIL: $4 (looked for /$3/)"; fail=1; fi
}
count_nth() { # command substring, which match, regex, wanted count, description
  local f n; f=$(nth "$1" "$2")
  n=$(grep -c -E -- "$3" "${f%.cmd}.out" 2>/dev/null)
  if [ "$n" = "$4" ]; then say "- PASS: $5"; else say "- FAIL: $5 (counted $n, wanted $4)"; fail=1; fi
}
tx() { # counters output file, interface: TX_OK without commas
  awk -v i="$2" '$1==i{gsub(",","",$9); print $9+0}' "$1"
}
one_uplink() { # which "show interfaces counters", description
  local f a b hi lo; f=$(nth "show interfaces counters" "$1"); f="${f%.cmd}.out"
  a=$(tx "$f" Ethernet0); b=$(tx "$f" Ethernet4)
  hi=$(( a > b ? a : b )); lo=$(( a > b ? b : a ))
  if [ "$hi" -ge 1500 ] && [ "$lo" -lt 100 ]; then say "- PASS: $2 (Ethernet0 $a, Ethernet4 $b)"
  else say "- FAIL: $2 (Ethernet0 $a, Ethernet4 $b; wanted one at 1500+ and the other under 100)"; fail=1; fi
}
both_uplinks() { # which "show interfaces counters", description
  local f a b lo; f=$(nth "show interfaces counters" "$1"); f="${f%.cmd}.out"
  a=$(tx "$f" Ethernet0); b=$(tx "$f" Ethernet4)
  lo=$(( a > b ? b : a ))
  if [ $(( a + b )) -ge 1000 ] && [ $(( lo * 100 )) -ge $(( (a + b) * 3 )) ]; then say "- PASS: $2 (Ethernet0 $a, Ethernet4 $b)"
  else say "- FAIL: $2 (Ethernet0 $a, Ethernet4 $b; wanted each with 3% or more)"; fail=1; fi
}

say "## Promises" ""
count_nth "vtysh -c 'show ip route 10.10.3.0/24'" 1 "via Ethernet" 2 "FRR route has two next hops"
count_nth "ip route show 10.10.3.0/24" 1 "nexthop via" 2 "kernel route has two nexthop lines"
count_nth "vtysh -c 'show ip route 10.10.3.0/24'" 2 "via Ethernet" 1 "maximum-paths 1 leaves one next hop"
count_nth "vtysh -c 'show ip route 10.10.3.0/24'" 3 "via Ethernet" 2 "maximum-paths 8 gives two again"
one_uplink 1 "one flow, L3 hash: one uplink carries it"
one_uplink 2 "16 flows, L3 hash: all on one uplink"
expect_nth "sysctl net.ipv4.fib_multipath_hash_policy" 1 "= 0" "hash policy starts at 0"
expect_nth "sysctl -w net.ipv4.fib_multipath_hash_policy=1" 1 "= 1" "hash policy set to 1"
both_uplinks 3 "16 flows, L4 hash: both uplinks carry traffic"
one_uplink 4 "one flow, L4 hash: still one uplink"
expect_nth "for p in" 1 "done" "16 source ports sent"
both_uplinks 5 "source-port entropy: both uplinks carry traffic"

say "" "## Fabric check after the lab" "" '```'
bash scripts/fabric-check.sh > "$out_dir/check.txt" 2>&1 || fail=1
cat "$out_dir/check.txt"; say '```' ""
if [ "$fail" = 0 ]; then say "Lab 04 behaved as written."; else say "Lab 04 did NOT behave as written."; fi
exit "$fail"
