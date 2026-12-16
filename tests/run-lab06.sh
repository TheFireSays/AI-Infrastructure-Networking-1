#!/usr/bin/env bash
# Tests lab 04 on the finished fabric: runs every tagged block in the lab's
# README in order, and checks the outputs the page promises.
# Writes Markdown. Exit code is 0 only if every promise held.
# Usage: bash tests/run-lab06.sh > report.md
here="$(cd "$(dirname "$0")" && pwd)"
top="$here/.."
readme="$top/labs/06-vxlan-evpn/README.md"
fail=0
say() { printf '%s\n' "$@"; }
out_dir=/tmp/lab06; rm -rf "$out_dir"; mkdir -p "$out_dir"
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

say "# Lab 06 test" "" "Every tagged command from the README, in order." ""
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
  # The waits a student makes by reading and typing.
  case "$cmd" in
    *"neighbor 10.0.2.3 activate"*) sleep 20 ;;
    "config interface mtu Ethernet4 "*) sleep 3 ;;
    "ip link set dev vtep-100 mtu 9000") sleep 1 ;;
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
say "## Promises" ""
expect_nth "show vxlan interface" 1 "SIP +: 10\.255\.0\.11" "leaf1 VTEP source is its loopback"
expect_nth "show vxlan vlanvnimap" 1 "Vlan100 +\| +10100" "leaf1 maps VLAN 100 to VNI 10100"
expect_nth "show vxlan vlanvnimap" 2 "Vlan100 +\| +10100" "leaf2 maps VLAN 100 to VNI 10100"
count_nth "show bgp l2vpn evpn summary" 1 "^10\.0\.[12]\.0 .* [0-9]+ +[0-9]+ spine[12] *$" 2 "EVPN sessions up to both spines"
expect_nth "route type multicast" 1 "\[3\]:\[0\]:\[32\]:\[10\.255\.0\.12\]" "type 3 route from leaf2"
expect_nth "show evpn vni 10100" 1 "10\.255\.0\.12 flood: HER" "flood list has leaf2, head-end replication"
expect_nth "ping -c 3 192.168.100.14" 1 "3 received" "gpu2 reaches gpu4 over the overlay"
expect_nth "ping -c 3 192.168.100.14" 1 "ttl=64" "replies come back with TTL 64"
expect_nth "show evpn mac vni 10100" 1 "remote +10\.255\.0\.12" "gpu4's MAC is remote behind leaf2"
expect_nth "show evpn mac vni 10100" 1 "local +Ethernet12" "gpu2's MAC is local on Ethernet12"
expect_nth "route type macip" 1 "\[2\]:\[0\]:\[48\]" "type 2 MAC routes"
expect_nth "-c 2 -i any 'udp port 4789 and ip[2:2] > 120'" 1 "vni 10100" "capture shows VNI 10100"
expect_nth "-c 2 -i any 'udp port 4789 and ip[2:2] > 120'" 1 "length 134" "outer packet is 134 bytes"
expect_nth "-c 2 -i any 'udp port 4789 and ip[2:2] > 120'" 1 "length 84" "inner packet is 84 bytes"
expect_nth "-M do -s 1472" 1 "2 received" "1500-byte packet crosses the overlay"
expect_nth "ping -c 2 -W 2 -M do -s 8972" 1 "100% packet loss" "9000-byte packet is lost"
expect_not_nth "ping -c 2 -W 2 -M do -s 8972" 1 "mtu|[Ff]rag" "and nothing says why"
expect_nth "show interfaces status Ethernet0" 1 "9100" "uplink MTU is 9100"
expect_nth "ip -o link show vtep-100" 1 "mtu 1500" "vtep-100 MTU is 1500"
expect_nth "ping -c 2 -W 2 -M do -s 8972" 2 "2 received" "9000-byte packet crosses after the fix"
expect_nth "and greater 8000" 1 "length 9050" "outer packet is 9050 bytes"
expect_nth "ping -c 3 -W 2 -M do -s 8972" 1 "8950" "with a 9000 underlay the host is told mtu 8950"
expect_nth "-M do -s 8922" 1 "2 received" "8950-byte packet still crosses"

say "" "## Underlay after the lab" "" '```'
docker exec clab-fabric-gpu1 ping -c 2 -W 2 10.10.3.11 > "$out_dir/u1.txt" 2>&1; cat "$out_dir/u1.txt"
docker exec clab-fabric-leaf1 vtysh -c 'show bgp summary' | tail -4 | tee "$out_dir/u2.txt"
say '```' ""
grep -q "2 received" "$out_dir/u1.txt" && say "- PASS: gpu1 still reaches gpu3" || { say "- FAIL: gpu1 can't reach gpu3"; fail=1; }
[ "$(grep -cE ' spine[12] *$' "$out_dir/u2.txt")" = 2 ] && say "- PASS: leaf1's BGP sessions still up" || { say "- FAIL: leaf1's BGP sessions"; fail=1; }
if [ "$fail" = 0 ]; then say "Lab 06 behaved as written."; else say "Lab 06 did NOT behave as written."; fi
exit "$fail"
