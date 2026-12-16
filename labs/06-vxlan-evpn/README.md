# Lab 8A: An overlay with VXLAN and EVPN, and the 50 bytes it costs

*Course 1 calls this Lab 8A. In this repo it's the folder `labs/06-vxlan-evpn`.*

**Time:** about 60 minutes. **Starts from:** the finished fabric (`make up`).
**Ends with:** `make reset`, because this lab takes gpu2 and gpu4 off their
routed subnets.

## What

The fabric you built is the **underlay**: routed links, BGP, ECMP. An
**overlay** is a virtual network that rides on top of it. Here you'll put gpu2
(on leaf1) and gpu4 (on leaf2) in one Layer 2 network, VLAN 100, as if they
were plugged into the same switch, though a routed fabric sits between them.

- **VXLAN** carries the overlay. The leaf (called a VTEP, a VXLAN tunnel
  endpoint) wraps each Ethernet frame in a UDP packet addressed to the other
  leaf's loopback. The VNI (VXLAN network identifier, 10100 here) says which
  virtual network the frame belongs to.
- **EVPN** is the control plane. It's an extra BGP address family in which
  each leaf announces which VNIs it serves and which MAC addresses sit
  behind it, so the leaves don't have to learn that by flooding.

## Why

Most back-end GPU fabrics are pure routed underlay, like the one you've built
so far, with no overlay: every byte of header and every layer of state costs
something at that scale. You still need overlays because they show up in the
places around the GPUs: multi-tenant GPU clouds keep each tenant in its own
VNI, and front-end and storage networks often run EVPN. When you meet one,
three things matter:

- **MTU.** VXLAN adds 50 bytes to every frame. If the underlay has no room
  for them, big frames are lost, often silently.
- **Hashing.** The outer header is all the underlay sees. VXLAN puts a hash of
  the inner headers in the outer UDP source port (RFC 7348 recommends it), so
  the ECMP you set up in Lab 6B can still spread overlay flows.
- **Troubleshooting has layers.** A ping can fail in the overlay while the
  underlay is perfect. You need to know which layer to look at.

## How

Blocks marked **codespace** run in the codespace terminal. The others run in a
shell or `vtysh` on the node they name (`docker exec -it clab-fabric-leaf1
bash`).

### Part 1: Make leaf1 a VTEP

gpu2 hangs off leaf1's Ethernet12, which is a routed port with gpu2's gateway
on it. Turn it into a VLAN 100 access port instead, then create the VTEP:

<!-- on: leaf1 shell -->
```
config interface ip remove Ethernet12 10.10.2.1/24
config vlan add 100
config vlan member add -u 100 Ethernet12
config vxlan add vtep 10.255.0.11
config vxlan evpn_nvo add nvo vtep
config vxlan map add vtep 100 10100
show vxlan interface
show vxlan vlanvnimap
```

Line by line: take the IP address off the port; create VLAN 100; make
Ethernet12 an untagged (`-u`) member; create a VTEP whose source address is
leaf1's loopback, 10.255.0.11; tell it to learn remote VTEPs from EVPN (the
`nvo`, network virtualization overlay); and map VLAN 100 to VNI 10100.

The loopback is the right source because it doesn't belong to any one link.
Lab 6A already put it in BGP, so every switch knows how to reach it, over
both spines.

### Part 2: Make leaf2 a VTEP

The same on leaf2, with its own port address and loopback:

<!-- on: leaf2 shell -->
```
config interface ip remove Ethernet12 10.10.4.1/24
config vlan add 100
config vlan member add -u 100 Ethernet12
config vxlan add vtep 10.255.0.12
config vxlan evpn_nvo add nvo vtep
config vxlan map add vtep 100 10100
show vxlan vlanvnimap
```

### Part 3: Turn on EVPN in BGP

EVPN rides on the BGP sessions you already have. Each leaf activates the
`l2vpn evpn` address family toward both spines and advertises its VNIs:

<!-- on: leaf1 vtysh -->
```
configure terminal
router bgp 65101
 address-family l2vpn evpn
  neighbor 10.0.1.0 activate
  neighbor 10.0.2.0 activate
  advertise-all-vni
 exit-address-family
end
```

<!-- on: leaf2 vtysh -->
```
configure terminal
router bgp 65102
 address-family l2vpn evpn
  neighbor 10.0.1.2 activate
  neighbor 10.0.2.2 activate
  advertise-all-vni
 exit-address-family
end
```

The spines carry no VNIs of their own. They only pass the EVPN routes between
the leaves, so they just activate the address family:

<!-- on: spine1 vtysh -->
```
configure terminal
router bgp 65100
 address-family l2vpn evpn
  neighbor 10.0.1.1 activate
  neighbor 10.0.1.3 activate
 exit-address-family
end
```

<!-- on: spine2 vtysh -->
```
configure terminal
router bgp 65100
 address-family l2vpn evpn
  neighbor 10.0.2.1 activate
  neighbor 10.0.2.3 activate
 exit-address-family
end
```

Give the sessions a few seconds, then look from leaf1:

<!-- on: leaf1 shell -->
```
vtysh -c 'show bgp l2vpn evpn summary'
vtysh -c 'show bgp l2vpn evpn route type multicast'
vtysh -c 'show evpn vni 10100'
```

No host has sent anything yet, and EVPN already has routes. They're type 3
routes, written `[3]:[0]:[32]:[10.255.0.12]`: leaf2 saying "I'm a VTEP for VNI
10100, send me this VNI's flooded traffic". Flooded traffic is broadcast,
unknown destinations and multicast, ARP above all. `show evpn vni 10100` turns
that into a flood list: `10.255.0.12 flood: HER`. HER is head-end
replication: leaf1 copies each flooded frame once per remote VTEP, so the
underlay needs no multicast.

You'll see each route twice, once through each spine. That's ECMP again, now
for the overlay's control plane.

### Part 4: Two hosts, one Layer 2 network

Give gpu2 and gpu4 addresses in a new subnet:

<!-- on: gpu2 shell -->
```
ip addr add 192.168.100.12/24 dev eth1
```

<!-- on: gpu4 shell -->
```
ip addr add 192.168.100.14/24 dev eth1
```

Predict: gpu2's ping to gpu4 will cross leaf1, a spine and leaf2. What TTL
will the replies show?

<!-- on: gpu2 shell -->
```
ping -c 3 192.168.100.14
```

`ttl=64`, the value gpu4 started with: no router touched the inner packet,
because to gpu2 and gpu4 this is one Ethernet segment. Now see what the ping
taught EVPN:

<!-- on: leaf1 shell -->
```
vtysh -c 'show evpn mac vni 10100'
vtysh -c 'show bgp l2vpn evpn route type macip'
```

Two MACs: gpu2's is `local` on Ethernet12, gpu4's is `remote` behind VTEP
10.255.0.12. leaf2 learned gpu4's MAC on its port and announced it in a type 2
route, `[2]:[0]:[48]:[aa:...]`. That's how leaf1 knew where to send the
frame without flooding it.

### Part 5: Look at the wire

From the codespace terminal, capture on leaf1 in the background (`&`) and
ping from gpu2 while it runs:

<!-- on: codespace shell -->
```
docker exec clab-fabric-leaf1 timeout 8 tcpdump -n -v -c 2 -i any 'udp port 4789 and ip[2:2] > 120' & sleep 2; docker exec clab-fabric-gpu2 ping -c 2 192.168.100.14 > /dev/null; wait
```

`ip[2:2] > 120` reads the outer IP header's total-length field (2 bytes,
starting at byte 2) and keeps only packets longer than 120 bytes. That skips
the small IPv6 housekeeping packets (router solicitations) that also cross the
overlay, so the capture keeps your ping. The `sleep 2` gives tcpdump time to
start before the first ping leaves.
`-i any` sees the same packet twice, once on the switch uplink the hash chose
(`Ethernet0` or `Ethernet4`) and once on the container's `eth1` or `eth2`
underneath it.

Each packet prints in two layers. The first line is the outer packet:
`10.255.0.11.NNNNN > 10.255.0.12.4789`, UDP to port 4789, the VXLAN port,
from loopback to loopback, `length 134`. Under it, `VXLAN ... vni 10100`, then
the inner packet: gpu2 to gpu4, ICMP, `length 84`.

134 − 84 = 50 bytes of overhead: the inner Ethernet header (14), the VXLAN
header (8), UDP (8) and the outer IP header (20). The leaf also adds an outer
Ethernet header for each hop, which isn't counted against the IP MTU.

### Part 6: Where jumbo frames stop

The hosts and switch ports use jumbo frames: MTU 9000 on the hosts, 9100 on
the switches. Try a full 1500-byte packet and a full 9000-byte one across the
overlay, with "don't fragment" set (`-M do`). 1472 and 8972 are the payload
sizes: add 28 bytes of IP and ICMP header and you get 1500 and 9000.

<!-- on: gpu2 shell -->
```
ping -c 2 -W 2 -M do -s 1472 192.168.100.14
ping -c 2 -W 2 -M do -s 8972 192.168.100.14
```

The 1500-byte ping works. The 9000-byte one is lost, and nothing says why: no
error, no ICMP message, only silence. That's what an MTU problem in an overlay
usually looks like. Find the narrow point:

<!-- on: leaf1 shell -->
```
show interfaces status Ethernet0
ip -o link show vtep-100
```

The uplink is 9100, but `vtep-100` is 1500. On this virtual switch, Linux does
the VXLAN encapsulation with a device called `vtep-100`, and SONiC created it
with the default MTU. A hardware switch has no such device: the chip
encapsulates, and you'd set the MTU on the VLAN interface and the underlay
ports. The lesson is the same either way: every hop of the overlay's path
needs room for the frame. Raise it on both leaves:

<!-- on: leaf1 shell -->
```
ip link set dev vtep-100 mtu 9000
```

<!-- on: leaf2 shell -->
```
ip link set dev vtep-100 mtu 9000
```

<!-- on: gpu2 shell -->
```
ping -c 2 -W 2 -M do -s 8972 192.168.100.14
```

And see how big it is on the underlay:

<!-- on: codespace shell -->
```
docker exec clab-fabric-leaf1 timeout 6 tcpdump -n -v -c 1 -i any 'udp port 4789 and greater 8000' 2>/dev/null | grep -o 'length [0-9]*' & sleep 1; docker exec clab-fabric-gpu2 ping -c 1 -M do -s 8972 192.168.100.14 > /dev/null; wait
```

The filter `greater 8000` keeps only big packets, so the capture skips the
small VXLAN packets the fabric sends on its own, like ARP. The outer packet is
9050 bytes, carrying a 9000-byte inner packet. It fits
because the underlay is 9100. This is why the fabric runs its switch ports at
9100 and its hosts at 9000: the gap is room for an overlay.

### Part 7: Leave no room

Take the room away. Set leaf1's uplinks to 9000:

<!-- on: leaf1 shell -->
```
config interface mtu Ethernet0 9000
config interface mtu Ethernet4 9000
```

<!-- on: gpu2 shell -->
```
ping -c 3 -W 2 -M do -s 8972 192.168.100.14
ping -c 2 -W 2 -M do -s 8922 192.168.100.14
```

Now the 9000-byte ping fails, and this time the host is told: `mtu=8950`.
leaf1 worked out that 9000 − 50 = 8950 bytes is the most the tunnel can carry
and told gpu2 with an ICMP "too big" message (Linux does this for its VXLAN
devices), much like path MTU discovery in Lab 7A. A packet 50 bytes smaller, 8922 + 28 = 8950, gets
through. Don't count on that message from a switch chip: most just drop the
oversized packet, and you're back to the silent loss of Part 6.

Put the uplinks back:

<!-- on: leaf1 shell -->
```
config interface mtu Ethernet0 9100
config interface mtu Ethernet4 9100
```

### Start over

`make reset` rebuilds the fabric with gpu2 and gpu4 back on their routed
subnets. Run it before the next lab.

## Check yourself

1. Hosts in an overlay use MTU 9000. What's the smallest underlay IP MTU that
   carries their largest packets?
2. Why does EVPN send type 3 routes before any host has talked?
3. gpu2's ping to gpu4 crossed three switches and came back with TTL 64. Why
   didn't the TTL go down?
4. A tenant says big transfers hang but small requests work, and ping works.
   What do you check first?

Answers:

1. 9050: 9000 plus 50 bytes of VXLAN overhead. Real fabrics leave more room,
   like this one's 9100.
2. The first frames between hosts are ARP broadcasts. Each VTEP needs to know
   which other VTEPs serve the VNI before then, so it can copy flooded frames
   to them.
3. TTL counts routers that forward the packet. The switches forwarded the
   outer packet; the inner one was carried inside it unchanged. Look at the
   outer TTL in the Part 5 capture to see the underlay hops.
4. MTU along the overlay path: a ping with `-M do` and a large size, as in Part
   6. Small packets fit and big ones don't, and often nothing reports it.

Answer to Part 4: 64.
