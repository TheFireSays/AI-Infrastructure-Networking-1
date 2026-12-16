#!/usr/bin/env bash
# Tests make save and make restore the way a student meets them: build the
# fabric by hand (Lab 6A on blank switches), add BFD and an MTU change, save,
# stop every node as a codespace stop does, restore, and check that BGP, BFD,
# the MTU and reachability all came back. Writes a Markdown report.
# Usage: bash tests/run-save-restore.sh > report.md   (start from make blank)
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/.."
fail=0
say() { printf '%s\n' "$@"; }
run() { local node="$1"; shift; timeout 60 docker exec "clab-fabric-$node" bash -c "$*" 2>&1; }
check() { # description, command; passes when the command succeeds
  local d="$1"; shift
  if out="$("$@" 2>&1)"; then say "PASS  $d"; else say "FAIL  $d" '```' "$out" '```'; fail=1; fi
}

say "# Save and restore test" ""
say "## Build the fabric by hand (Lab 6A)" "" '```'
bash "$here/run-lab01.sh" > /tmp/lab01.md 2>&1; rc=$?
tail -3 /tmp/lab01.md
say '```' ""
[ "$rc" -eq 0 ] || { say "Lab 6A didn't build the fabric; stopping."; exit 1; }

say "## Add BFD between leaf1 and spine1, and MTU 9100 on that link" "" '```'
for n in leaf1 spine1; do run "$n" '/usr/lib/frr/bfdd -A 127.0.0.1 -d'; done
sleep 3
printf 'configure terminal\nbfd\n profile fast\n  transmit-interval 300\n  receive-interval 300\n  detect-multiplier 3\n exit\nexit\nrouter bgp 65101\n neighbor 10.0.1.0 bfd profile fast\nend\n' |
  docker exec -i clab-fabric-leaf1 vtysh
printf 'configure terminal\nbfd\n profile fast\n  transmit-interval 300\n  receive-interval 300\n  detect-multiplier 3\n exit\nexit\nrouter bgp 65100\n neighbor 10.0.1.1 bfd profile fast\nend\n' |
  docker exec -i clab-fabric-spine1 vtysh
run leaf1 'config interface mtu Ethernet0 9100'
run spine1 'config interface mtu Ethernet0 9100'
sleep 10
run leaf1 "vtysh -c 'show bfd peers brief'"
say '```' ""

bfd_up()  { run leaf1 "vtysh -c 'show bfd peers brief'" | grep -q '10.0.1.0.*up'; }
mtu_9100() { run leaf1 'show interfaces status Ethernet0' | grep -q 9100; }
check "BFD up before save" bfd_up
check "MTU 9100 before save" mtu_9100

say "" "## make save" "" '```'
make -C "$root" save; rc=$?
say '```' ""
[ "$rc" -eq 0 ] || fail=1

say "## Stop every node, as a codespace stop does" "" '```'
docker ps -q --filter name=clab-fabric- | xargs -r docker stop -t 5
docker ps --filter name=clab-fabric- --format '{{.Names}} {{.Status}}'
say '```' ""

say "## make restore" "" '```'
make -C "$root" restore; rc=$?
say '```' ""
[ "$rc" -eq 0 ] || fail=1

say "## After the restore" "" '```'
bash "$root/scripts/fabric-check.sh"; rc=$?
say '```' ""
[ "$rc" -eq 0 ] || fail=1
sleep 10
check "BFD up after restore" bfd_up
check "MTU 9100 after restore" mtu_9100
check "BGP neighbor descriptions kept" bash -c "docker exec clab-fabric-leaf1 vtysh -c 'show running-config' | grep -q 'neighbor 10.0.1.0 description'"
say "" '```'
run leaf1 "vtysh -c 'show bgp summary'; vtysh -c 'show bfd peers brief'; show interfaces status"
say '```' ""
say "## Pingmesh" "" '```'
pm="$(bash "$root/scripts/pingmesh.sh")"
say "$pm" '```' ""
if printf '%s' "$pm" | grep -qE 'lost|[0-9]/3'; then say "FAIL  some hosts can't reach each other"; fail=1; else say "PASS  every host reaches every other host"; fi
say ""

if [ "$fail" -eq 0 ]; then say "Save and restore behaved as written."; else say "Save and restore did NOT behave as written. See above."; fi
exit "$fail"
