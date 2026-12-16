#!/usr/bin/env bash
# Breaks the fabric on purpose, records what the show commands say, then fixes it.
# These are the troubleshooting demos from the getting-started lesson.
c="clab-fabric-leaf1"
run() { echo "\$ $1"; timeout 60 docker exec "$c" bash -c "$1" 2>&1 | head -30; echo; }
pause() { sleep "$1"; }

echo "# Troubleshooting demo results on leaf1"
echo
echo '## Break 1: uplink shut down'
echo '```'
run "config interface shutdown Ethernet0"
pause 10
run "show interfaces status Ethernet0"
run "vtysh -c 'show bgp summary'"
run "vtysh -c 'show ip route 10.10.3.0/24'"
run "config interface startup Ethernet0"
pause 20
run "vtysh -c 'show bgp summary'"
echo '```'
echo
echo '## Break 2: wrong neighbor AS number'
echo '```'
run "vtysh -c 'configure terminal' -c 'router bgp 65101' -c 'neighbor 10.0.1.0 remote-as 65199'"
pause 15
run "vtysh -c 'show bgp summary'"
run "vtysh -c 'show bgp neighbors 10.0.1.0' | grep -iE 'BGP state|Last reset|notification|remote AS'"
run "show logging | grep -i bgp | tail -5"
run "vtysh -c 'configure terminal' -c 'router bgp 65101' -c 'neighbor 10.0.1.0 remote-as 65100'"
pause 20
run "vtysh -c 'show bgp summary'"
echo '```'
echo
echo '## Break 3: wrong IP on an uplink'
echo '```'
run "config interface ip remove Ethernet4 10.0.2.1/31"
run "config interface ip add Ethernet4 10.0.2.5/31"
pause 15
run "ip -br addr show Ethernet4"
run "ping -c 2 -W 1 10.0.2.0"
run "vtysh -c 'show bgp summary'"
run "config interface ip remove Ethernet4 10.0.2.5/31"
run "config interface ip add Ethernet4 10.0.2.1/31"
pause 20
run "vtysh -c 'show bgp summary'"
echo '```'
echo
echo '## Break 4: BGP process stopped'
echo '```'
run "supervisorctl stop bgpd"
run "vtysh -c 'show bgp summary'"
run "supervisorctl status bgpd"
run "supervisorctl start bgpd"
pause 5
run "vtysh -c 'show bgp summary'"
run "vtysh -c 'show running-config' | grep -A3 'router bgp'"
echo '# A freshly started bgpd has an empty config. Load the saved one:'
run "vtysh -b"
pause 25
run "vtysh -c 'show bgp summary'"
echo '```'
echo
echo '## Counters while traffic flows'
echo '```'
run "sonic-clear counters"
echo '$ (on gpu1) ping -c 50 -i 0.05 -q 10.10.3.11'
docker exec clab-fabric-gpu1 ping -c 50 -i 0.05 -q 10.10.3.11 2>&1 | tail -2
pause 3
run "show interfaces counters"
run "show interfaces counters rif"
echo '```'
echo
echo '## Tools on the GPU hosts'
echo '```'
host() { echo "\$ (on $1) $2"; timeout 60 docker exec "clab-fabric-$1" sh -c "$2" 2>&1 | head -20; echo; }
host gpu1 "traceroute -n -w 1 -q 1 10.10.3.11"
host gpu1 "which iperf3 traceroute mtr tcpdump"
host gpu1 "mtr -n -r -c 3 10.10.3.11"
docker exec -d clab-fabric-gpu3 iperf3 -s -1 >/dev/null 2>&1
sleep 2
host gpu1 "iperf3 -c 10.10.3.11 -t 3 -P 4 | tail -4"
echo '```'
