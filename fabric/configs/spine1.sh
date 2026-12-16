#!/bin/bash
# spine1: one link to each leaf.
#   Ethernet0 -> leaf1   Ethernet4 -> leaf2
bash /configs/wait-for-ports.sh Ethernet4 || exit 1
bash /configs/lab-shims.sh

# Blank mode (make blank): the switch comes up with no addresses and no BGP,
# so you configure it yourself. Lab 01 walks you through it.
MODE="${LAB_MODE:-$(cat /configs/lab-mode 2>/dev/null || echo full)}"
if [ "$MODE" = blank ]; then
  supervisorctl start bgpd   # bgpd is stopped on this image; start it so vtysh can configure BGP
  for c in port rif queue pg-drop watermark; do counterpoll $c enable 2>/dev/null; done
  config save -y
  exit 0
fi

# Layer 3 addresses
config loopback add Loopback0 2>/dev/null || true
config interface ip add Loopback0 10.255.0.1/32
config interface ip add Ethernet0 10.0.1.0/31
config interface ip add Ethernet4 10.0.1.2/31

# Ports start admin down on SONiC
config interface startup Ethernet0
config interface startup Ethernet4

# BGP runs in FRR. On this image bgpd is stopped until you start it.
supervisorctl start bgpd
sleep 3
vtysh <<'VTY'
configure terminal
router bgp 65100
 bgp router-id 10.255.0.1
 no bgp ebgp-requires-policy
 neighbor 10.0.1.1 remote-as 65101
 neighbor 10.0.1.1 description leaf1
 neighbor 10.0.1.3 remote-as 65102
 neighbor 10.0.1.3 description leaf2
 address-family ipv4 unicast
  network 10.255.0.1/32
  maximum-paths 8
 exit-address-family
end
write memory
VTY

# Turn on the port, queue and PFC counters ("show interfaces counters" and friends)
for c in port rif queue pg-drop watermark; do counterpoll $c enable 2>/dev/null; done

config save -y
