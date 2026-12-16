#!/usr/bin/env bash
# Tests lab 04 on the finished fabric: runs every tagged block in the lab's
# README in order, and checks the outputs the page promises.
# Writes Markdown. Exit code is 0 only if every promise held.
# Usage: bash tests/run-lab05.sh > report.md
here="$(cd "$(dirname "$0")" && pwd)"
top="$here/.."
readme="$top/labs/05-qos/README.md"
fail=0
say() { printf '%s\n' "$@"; }
out_dir=/tmp/lab05; rm -rf "$out_dir"; mkdir -p "$out_dir"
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

say "# Lab 05 test" "" "Every tagged command from the README, in order." ""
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
say "## Promises" ""
expect_nth "hgetall 'PORT_QOS_MAP|Ethernet0'" 1 "^\\{\\}$" "fresh fabric: no QoS on Ethernet0"
expect_nth "pfc show priority Ethernet0" 1 "Cannot find interface" "fresh fabric: pfc show can't find the port"
expect_nth "hgetall 'DSCP_TO_TC_MAP|AZURE'" 1 "'26': '1'" "default map puts DSCP 26 in class 1"
expect_nth "hgetall 'PORT_QOS_MAP|Ethernet0'" 2 "'pfc_enable': '3,4'" "after reload: PFC on 3,4"
expect_nth "hgetall 'PORT_QOS_MAP|Ethernet0'" 2 "'dscp_to_tc_map': 'AZURE'" "after reload: DSCP map on the port"
expect_nth "hgetall 'QUEUE|Ethernet0|3'" 1 "AZURE_LOSSLESS" "queue 3 has the WRED/ECN profile"
expect_nth "pfc show priority Ethernet0" 2 "Ethernet0 +3,4" "pfc show lists 3,4"
count_nth "show bgp summary" 1 "^10\\.0\\.[12]\\.0 .* [0-9]+ +[0-9]+ spine[12] *$" 2 "BGP still up after the reload"
expect_nth "hget 'DSCP_TO_TC_MAP|AZURE' 26" 1 "^1$" "DSCP 26 in class 1 before the change"
expect_nth "hget 'DSCP_TO_TC_MAP|AZURE' 48" 1 "^6$" "DSCP 48 in class 6"
expect_nth "hget 'DSCP_TO_TC_MAP|AZURE' 26" 2 "^3$" "DSCP 26 in class 3 after config load"
expect_nth "SAI_QOS_MAP_ATTR_MAP_TO_VALUE_LIST" 1 '"tc":3' "ASIC_DB has DSCP 26 to class 3"
expect_nth "pfc show priority Ethernet0" 3 "Ethernet0 +3$" "pfc show lists only 3"
expect_nth "SAI_PORT_ATTR_PRIORITY_FLOW_CONTROL" 1 "^ +4 8$" "ASIC_DB: four ports with bitmask 8"
expect_nth "SAI_PORT_ATTR_PRIORITY_FLOW_CONTROL" 1 "^ +28 24$" "ASIC_DB: 28 ports still with bitmask 24"
expect_nth "ecnconfig -l" 1 "green_min_threshold +1048576" "default ECN minimum is 1 MB"
expect_nth "ecnconfig -l" 2 "green_min_threshold +150000" "new ECN minimum in CONFIG_DB"
expect_nth "SAI_WRED_ATTR_GREEN_MIN_THRESHOLD" 1 "^150000$" "new ECN minimum in ASIC_DB"
expect_nth "show pfcwd config" 1 "Ethernet0 +drop +200 +200" "watchdog on Ethernet0, 200 ms"
count_nth "show pfcwd config" 1 "drop +200 +200" 4 "watchdog on all four ports"
expect_nth "ping -c 1 -Q 0x68" 1 "tos 0x68, ttl 64" "request leaves gpu1 with TOS 0x68"
expect_nth "ping -c 1 -Q 0x68" 1 "tos 0x68, ttl 61" "reply crosses the fabric with TOS 0x68"
expect_nth "show queue counters Ethernet0" 1 "UC3 +0 " "queue counters stay 0 on the virtual switch"
expect_nth "grep -c" 1 "^1$" "saved config has DSCP 26 to class 3"

say "" "## Fabric check after the lab" "" '```'
bash scripts/fabric-check.sh > "$out_dir/check.txt" 2>&1 || fail=1
cat "$out_dir/check.txt"; say '```' ""
if [ "$fail" = 0 ]; then say "Lab 05 behaved as written."; else say "Lab 05 did NOT behave as written."; fi
exit "$fail"
