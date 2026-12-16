#!/bin/bash
# leaf2: two uplinks and two GPU-facing ports.
#   Ethernet0 -> spine1   Ethernet4 -> spine2
#   Ethernet8 -> gpu3       Ethernet12 -> gpu4
bash /configs/wait-for-ports.sh Ethernet12 || exit 1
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
config interface ip add Loopback0 10.255.0.12/32
config interface ip add Ethernet0 10.0.1.3/31
config interface ip add Ethernet4 10.0.2.3/31
config interface ip add Ethernet8 10.10.3.1/24
config interface ip add Ethernet12 10.10.4.1/24

# Ports start admin down on SONiC
for port in Ethernet0 Ethernet4 Ethernet8 Ethernet12; do
  config interface startup $port
done

# BGP to both spines. maximum-paths lets both spine paths be used (ECMP).
supervisorctl start bgpd
sleep 3
vtysh <<'VTY'
configure terminal
router bgp 65102
 bgp router-id 10.255.0.12
 no bgp ebgp-requires-policy
 neighbor 10.0.1.2 remote-as 65100
 neighbor 10.0.1.2 description spine1
 neighbor 10.0.2.2 remote-as 65100
 neighbor 10.0.2.2 description spine2
 address-family ipv4 unicast
  network 10.255.0.12/32
  network 10.10.3.0/24
  network 10.10.4.0/24
  maximum-paths 8
 exit-address-family
end
write memory
VTY

# Turn on the port, queue and PFC counters ("show interfaces counters" and friends)
for c in port rif queue pg-drop watermark; do counterpoll $c enable 2>/dev/null; done

config save -y
