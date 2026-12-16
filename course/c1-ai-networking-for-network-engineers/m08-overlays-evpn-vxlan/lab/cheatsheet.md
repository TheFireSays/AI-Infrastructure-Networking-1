# Cheat sheet: Lab 8: One overlay network on your fabric

Every command and kit prompt this lab uses, in the order you meet them. Run the commands in the codespace terminal, from the labs repository's top folder, unless a block shows a switch prompt. The lab guide has what each result means, and the [SONiC cheat sheet](../../../../docs/SONIC-CHEATSHEET.md) has the everyday switch commands.

# From Lab 8A: An overlay with VXLAN and EVPN, and the 50 bytes it costs

The commands in [Lab 8A: An overlay with VXLAN and EVPN, and the 50 bytes it costs](../../../../labs/06-vxlan-evpn/README.md), by its own parts.

## Lab 8A, Part 1: Make leaf1 a VTEP
On leaf1 shell:

```bash
config interface ip remove Ethernet12 10.10.2.1/24
config vlan add 100
config vlan member add -u 100 Ethernet12
config vxlan add vtep 10.255.0.11
config vxlan evpn_nvo add nvo vtep
config vxlan map add vtep 100 10100
show vxlan interface
show vxlan vlanvnimap
```

## Lab 8A, Part 2: Make leaf2 a VTEP
On leaf2 shell:

```bash
config interface ip remove Ethernet12 10.10.4.1/24
config vlan add 100
config vlan member add -u 100 Ethernet12
config vxlan add vtep 10.255.0.12
config vxlan evpn_nvo add nvo vtep
config vxlan map add vtep 100 10100
show vxlan vlanvnimap
```

## Lab 8A, Part 3: Turn on EVPN in BGP
On leaf1 vtysh:

```bash
configure terminal
router bgp 65101
 address-family l2vpn evpn
  neighbor 10.0.1.0 activate
  neighbor 10.0.2.0 activate
  advertise-all-vni
 exit-address-family
end
```

On leaf2 vtysh:

```bash
configure terminal
router bgp 65102
 address-family l2vpn evpn
  neighbor 10.0.1.2 activate
  neighbor 10.0.2.2 activate
  advertise-all-vni
 exit-address-family
end
```

On spine1 vtysh:

```bash
configure terminal
router bgp 65100
 address-family l2vpn evpn
  neighbor 10.0.1.1 activate
  neighbor 10.0.1.3 activate
 exit-address-family
end
```

On spine2 vtysh:

```bash
configure terminal
router bgp 65100
 address-family l2vpn evpn
  neighbor 10.0.2.1 activate
  neighbor 10.0.2.3 activate
 exit-address-family
end
```

On leaf1 shell:

```bash
vtysh -c 'show bgp l2vpn evpn summary'
vtysh -c 'show bgp l2vpn evpn route type multicast'
vtysh -c 'show evpn vni 10100'
```

## Lab 8A, Part 4: Two hosts, one Layer 2 network
On gpu2 shell:

```bash
ip addr add 192.168.100.12/24 dev eth1
```

On gpu4 shell:

```bash
ip addr add 192.168.100.14/24 dev eth1
```

On gpu2 shell:

```bash
ping -c 3 192.168.100.14
```

On leaf1 shell:

```bash
vtysh -c 'show evpn mac vni 10100'
vtysh -c 'show bgp l2vpn evpn route type macip'
```

## Lab 8A, Part 5: Look at the wire
On codespace shell:

```bash
docker exec clab-fabric-leaf1 timeout 8 tcpdump -n -v -c 2 -i any 'udp port 4789 and ip[2:2] > 120' & sleep 2; docker exec clab-fabric-gpu2 ping -c 2 192.168.100.14 > /dev/null; wait
```

## Lab 8A, Part 6: Where jumbo frames stop
On gpu2 shell:

```bash
ping -c 2 -W 2 -M do -s 1472 192.168.100.14
ping -c 2 -W 2 -M do -s 8972 192.168.100.14
```

On leaf1 shell:

```bash
show interfaces status Ethernet0
ip -o link show vtep-100
```

On leaf1 shell:

```bash
ip link set dev vtep-100 mtu 9000
```

On leaf2 shell:

```bash
ip link set dev vtep-100 mtu 9000
```

On gpu2 shell:

```bash
ping -c 2 -W 2 -M do -s 8972 192.168.100.14
```

On codespace shell:

```bash
docker exec clab-fabric-leaf1 timeout 6 tcpdump -n -v -c 1 -i any 'udp port 4789 and greater 8000' 2>/dev/null | grep -o 'length [0-9]*' & sleep 1; docker exec clab-fabric-gpu2 ping -c 1 -M do -s 8972 192.168.100.14 > /dev/null; wait
```

## Lab 8A, Part 7: Leave no room
On leaf1 shell:

```bash
config interface mtu Ethernet0 9000
config interface mtu Ethernet4 9000
```

On gpu2 shell:

```bash
ping -c 3 -W 2 -M do -s 8972 192.168.100.14
ping -c 2 -W 2 -M do -s 8922 192.168.100.14
```

On leaf1 shell:

```bash
config interface mtu Ethernet0 9100
config interface mtu Ethernet4 9100
```

