# Lab 06 test

Every tagged command from the README, in order.

### 1. on leaf1 (shell, exit 0)

```
config interface ip remove Ethernet12 10.10.2.1/24
```

```

```

### 2. on leaf1 (shell, exit 0)

```
config vlan add 100
```

```

```

### 3. on leaf1 (shell, exit 0)

```
config vlan member add -u 100 Ethernet12
```

```

```

### 4. on leaf1 (shell, exit 0)

```
config vxlan add vtep 10.255.0.11
```

```

```

### 5. on leaf1 (shell, exit 0)

```
config vxlan evpn_nvo add nvo vtep
```

```

```

### 6. on leaf1 (shell, exit 0)

```
config vxlan map add vtep 100 10100
```

```

```

### 7. on leaf1 (shell, exit 0)

```
show vxlan interface
```

```
VTEP Information:

	VTEP Name : vtep, SIP  : 10.255.0.11
	NVO Name  : nvo,  VTEP : vtep
	Source interface  : Loopback0
```

### 8. on leaf1 (shell, exit 0)

```
show vxlan vlanvnimap
```

```
+---------+-------+
| VLAN    |   VNI |
+=========+=======+
| Vlan100 | 10100 |
+---------+-------+
Total count : 1
```

### 9. on leaf2 (shell, exit 0)

```
config interface ip remove Ethernet12 10.10.4.1/24
```

```

```

### 10. on leaf2 (shell, exit 0)

```
config vlan add 100
```

```

```

### 11. on leaf2 (shell, exit 0)

```
config vlan member add -u 100 Ethernet12
```

```

```

### 12. on leaf2 (shell, exit 0)

```
config vxlan add vtep 10.255.0.12
```

```

```

### 13. on leaf2 (shell, exit 0)

```
config vxlan evpn_nvo add nvo vtep
```

```

```

### 14. on leaf2 (shell, exit 0)

```
config vxlan map add vtep 100 10100
```

```

```

### 15. on leaf2 (shell, exit 0)

```
show vxlan vlanvnimap
```

```
+---------+-------+
| VLAN    |   VNI |
+=========+=======+
| Vlan100 | 10100 |
+---------+-------+
Total count : 1
```

### 16. on leaf1 (vtysh, exit 0)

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

```

Hello, this is FRRouting (version 10.4.1).
Copyright 1996-2005 Kunihiro Ishiguro, et al.

leaf1# configure terminal
leaf1(config)# router bgp 65101
leaf1(config-router)#  address-family l2vpn evpn
leaf1(config-router-af)#   neighbor 10.0.1.0 activate
leaf1(config-router-af)#   neighbor 10.0.2.0 activate
leaf1(config-router-af)#   advertise-all-vni
leaf1(config-router-af)#  exit-address-family
leaf1(config-router)# end
leaf1# 
```

### 17. on leaf2 (vtysh, exit 0)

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

```

Hello, this is FRRouting (version 10.4.1).
Copyright 1996-2005 Kunihiro Ishiguro, et al.

leaf2# configure terminal
leaf2(config)# router bgp 65102
leaf2(config-router)#  address-family l2vpn evpn
leaf2(config-router-af)#   neighbor 10.0.1.2 activate
leaf2(config-router-af)#   neighbor 10.0.2.2 activate
leaf2(config-router-af)#   advertise-all-vni
leaf2(config-router-af)#  exit-address-family
leaf2(config-router)# end
leaf2# 
```

### 18. on spine1 (vtysh, exit 0)

```
configure terminal
router bgp 65100
 address-family l2vpn evpn
  neighbor 10.0.1.1 activate
  neighbor 10.0.1.3 activate
 exit-address-family
end
```

```

Hello, this is FRRouting (version 10.4.1).
Copyright 1996-2005 Kunihiro Ishiguro, et al.

spine1# configure terminal
spine1(config)# router bgp 65100
spine1(config-router)#  address-family l2vpn evpn
spine1(config-router-af)#   neighbor 10.0.1.1 activate
spine1(config-router-af)#   neighbor 10.0.1.3 activate
spine1(config-router-af)#  exit-address-family
spine1(config-router)# end
spine1# 
```

### 19. on spine2 (vtysh, exit 0)

```
configure terminal
router bgp 65100
 address-family l2vpn evpn
  neighbor 10.0.2.1 activate
  neighbor 10.0.2.3 activate
 exit-address-family
end
```

```

Hello, this is FRRouting (version 10.4.1).
Copyright 1996-2005 Kunihiro Ishiguro, et al.

spine2# configure terminal
spine2(config)# router bgp 65100
spine2(config-router)#  address-family l2vpn evpn
spine2(config-router-af)#   neighbor 10.0.2.1 activate
spine2(config-router-af)#   neighbor 10.0.2.3 activate
spine2(config-router-af)#  exit-address-family
spine2(config-router)# end
spine2# 
```

### 20. on leaf1 (shell, exit 0)

```
vtysh -c 'show bgp l2vpn evpn summary'
```

```
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 0
RIB entries 3, using 384 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65100        18        20        3    0    0 00:00:19            2        3 spine1
10.0.2.0        4      65100        18        20        3    0    0 00:00:19            2        3 spine2

Total number of neighbors 2
```

### 21. on leaf1 (shell, exit 0)

```
vtysh -c 'show bgp l2vpn evpn route type multicast'
```

```
BGP table version is 1, local router ID is 10.255.0.11
Status codes: s suppressed, d damped, h history, * valid, > best, i - internal
Origin codes: i - IGP, e - EGP, ? - incomplete
EVPN type-1 prefix: [1]:[EthTag]:[ESI]:[IPlen]:[VTEP-IP]:[Frag-id]
EVPN type-2 prefix: [2]:[EthTag]:[MAClen]:[MAC]:[IPlen]:[IP]
EVPN type-3 prefix: [3]:[EthTag]:[IPlen]:[OrigIP]
EVPN type-4 prefix: [4]:[ESI]:[IPlen]:[OrigIP]
EVPN type-5 prefix: [5]:[EthTag]:[IPlen]:[IP]

   Network          Next Hop            Metric LocPrf Weight Path
                    Extended Community
Route Distinguisher: 10.255.0.11:2
 *>  [3]:[0]:[32]:[10.255.0.11]
                    10.255.0.11                        32768 i
                    ET:8 RT:65101:10100
Route Distinguisher: 10.255.0.12:2
 *>  [3]:[0]:[32]:[10.255.0.12]
                    10.255.0.12                            0 65100 65102 i
                    RT:65102:10100 ET:8
 *=  [3]:[0]:[32]:[10.255.0.12]
                    10.255.0.12                            0 65100 65102 i
                    RT:65102:10100 ET:8

Displayed 2 prefixes (3 paths) (of requested type)
```

### 22. on leaf1 (shell, exit 0)

```
vtysh -c 'show evpn vni 10100'
```

```
VNI: 10100
 Type: L2
 Vlan: 100
 Bridge: Bridge
 Tenant VRF: default
 VxLAN interface: vtep-100
 VxLAN ifIndex: 43
 SVI interface: Vlan100
 SVI ifIndex: 42
 Local VTEP IP: 10.255.0.11
 Mcast group: 0.0.0.0
 Remote VTEPs for this VNI:
  10.255.0.12 flood: HER
 Number of MACs (local and remote) known for this VNI: 1
 Number of ARPs (IPv4 and IPv6, local and remote) known for this VNI: 0
 Advertise-gw-macip: No
 Advertise-svi-macip: No
```

### 23. on gpu2 (shell, exit 0)

```
ip addr add 192.168.100.12/24 dev eth1
```

```

```

### 24. on gpu4 (shell, exit 0)

```
ip addr add 192.168.100.14/24 dev eth1
```

```

```

### 25. on gpu2 (shell, exit 0)

```
ping -c 3 192.168.100.14
```

```
PING 192.168.100.14 (192.168.100.14) 56(84) bytes of data.
64 bytes from 192.168.100.14: icmp_seq=1 ttl=64 time=1.51 ms
64 bytes from 192.168.100.14: icmp_seq=2 ttl=64 time=0.488 ms
64 bytes from 192.168.100.14: icmp_seq=3 ttl=64 time=0.461 ms

--- 192.168.100.14 ping statistics ---
3 packets transmitted, 3 received, 0% packet loss, time 2053ms
rtt min/avg/max/mdev = 0.461/0.820/1.511/0.488 ms
```

### 26. on leaf1 (shell, exit 0)

```
vtysh -c 'show evpn mac vni 10100'
```

```
Number of MACs (local and remote) known for this VNI: 2
Flags: N=sync-neighs, I=local-inactive, P=peer-active, X=peer-proxy
MAC               Type   Flags Intf/Remote ES/VTEP            VLAN  Seq #'s
aa:c1:ab:8e:29:52 local        Ethernet12                     100   0/0
aa:c1:ab:c7:99:9a remote       10.255.0.12                          0/0
```

### 27. on leaf1 (shell, exit 0)

```
vtysh -c 'show bgp l2vpn evpn route type macip'
```

```
BGP table version is 2, local router ID is 10.255.0.11
Status codes: s suppressed, d damped, h history, * valid, > best, i - internal
Origin codes: i - IGP, e - EGP, ? - incomplete
EVPN type-1 prefix: [1]:[EthTag]:[ESI]:[IPlen]:[VTEP-IP]:[Frag-id]
EVPN type-2 prefix: [2]:[EthTag]:[MAClen]:[MAC]:[IPlen]:[IP]
EVPN type-3 prefix: [3]:[EthTag]:[IPlen]:[OrigIP]
EVPN type-4 prefix: [4]:[ESI]:[IPlen]:[OrigIP]
EVPN type-5 prefix: [5]:[EthTag]:[IPlen]:[IP]

   Network          Next Hop            Metric LocPrf Weight Path
                    Extended Community
Route Distinguisher: 10.255.0.11:2
 *>  [2]:[0]:[48]:[aa:c1:ab:8e:29:52]
                    10.255.0.11                        32768 i
                    ET:8 RT:65101:10100
Route Distinguisher: 10.255.0.12:2
 *>  [2]:[0]:[48]:[aa:c1:ab:c7:99:9a]
                    10.255.0.12                            0 65100 65102 i
                    RT:65102:10100 ET:8
 *=  [2]:[0]:[48]:[aa:c1:ab:c7:99:9a]
                    10.255.0.12                            0 65100 65102 i
                    RT:65102:10100 ET:8

Displayed 2 prefixes (3 paths) (of requested type)
```

### 28. on codespace (shell, exit 0)

```
docker exec clab-fabric-leaf1 timeout 8 tcpdump -n -v -c 2 -i any 'udp port 4789 and ip[2:2] > 120' & sleep 2; docker exec clab-fabric-gpu2 ping -c 2 192.168.100.14 > /dev/null; wait
```

```
tcpdump: data link type LINUX_SLL2
tcpdump: listening on any, link-type LINUX_SLL2 (Linux cooked v2), snapshot length 262144 bytes
02:59:17.730943 Ethernet0 Out IP (tos 0x0, ttl 64, id 16399, offset 0, flags [none], proto UDP (17), length 134)
    10.255.0.11.58967 > 10.255.0.12.4789: VXLAN, flags [I] (0x08), vni 10100
IP (tos 0x0, ttl 64, id 51892, offset 0, flags [DF], proto ICMP (1), length 84)
    192.168.100.12 > 192.168.100.14: ICMP echo request, id 40477, seq 1, length 64
02:59:17.730970 eth1  Out IP (tos 0x0, ttl 64, id 16399, offset 0, flags [none], proto UDP (17), length 134)
    10.255.0.11.58967 > 10.255.0.12.4789: VXLAN, flags [I] (0x08), vni 10100
IP (tos 0x0, ttl 64, id 51892, offset 0, flags [DF], proto ICMP (1), length 84)
    192.168.100.12 > 192.168.100.14: ICMP echo request, id 40477, seq 1, length 64
2 packets captured
4 packets received by filter
0 packets dropped by kernel
```

### 29. on gpu2 (shell, exit 0)

```
ping -c 2 -W 2 -M do -s 1472 192.168.100.14
```

```
PING 192.168.100.14 (192.168.100.14) 1472(1500) bytes of data.
1480 bytes from 192.168.100.14: icmp_seq=1 ttl=64 time=0.554 ms
1480 bytes from 192.168.100.14: icmp_seq=2 ttl=64 time=0.461 ms

--- 192.168.100.14 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1054ms
rtt min/avg/max/mdev = 0.461/0.507/0.554/0.046 ms
```

### 30. on gpu2 (shell, exit 1)

```
ping -c 2 -W 2 -M do -s 8972 192.168.100.14
```

```
PING 192.168.100.14 (192.168.100.14) 8972(9000) bytes of data.

--- 192.168.100.14 ping statistics ---
2 packets transmitted, 0 received, 100% packet loss, time 1056ms
```

### 31. on leaf1 (shell, exit 0)

```
show interfaces status Ethernet0
```

```
  Interface        Lanes    Speed    MTU    FEC         Alias    Vlan    Oper    Admin    Type    Asym PFC
-----------  -----------  -------  -----  -----  ------------  ------  ------  -------  ------  ----------
  Ethernet0  25,26,27,28      10G   9100    N/A  fortyGigE0/0  routed      up       up     N/A         N/A
```

### 32. on leaf1 (shell, exit 0)

```
ip -o link show vtep-100
```

```
43: vtep-100: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue master Bridge state UNKNOWN mode DEFAULT group default qlen 1000\    link/ether 2a:f7:ca:73:24:23 brd ff:ff:ff:ff:ff:ff
```

### 33. on leaf1 (shell, exit 0)

```
ip link set dev vtep-100 mtu 9000
```

```

```

### 34. on leaf2 (shell, exit 0)

```
ip link set dev vtep-100 mtu 9000
```

```

```

### 35. on gpu2 (shell, exit 0)

```
ping -c 2 -W 2 -M do -s 8972 192.168.100.14
```

```
PING 192.168.100.14 (192.168.100.14) 8972(9000) bytes of data.
8980 bytes from 192.168.100.14: icmp_seq=1 ttl=64 time=0.620 ms
8980 bytes from 192.168.100.14: icmp_seq=2 ttl=64 time=0.517 ms

--- 192.168.100.14 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1009ms
rtt min/avg/max/mdev = 0.517/0.568/0.620/0.051 ms
```

### 36. on codespace (shell, exit 0)

```
docker exec clab-fabric-leaf1 timeout 6 tcpdump -n -v -c 1 -i any 'udp port 4789 and greater 8000' 2>/dev/null | grep -o 'length [0-9]*' & sleep 1; docker exec clab-fabric-gpu2 ping -c 1 -M do -s 8972 192.168.100.14 > /dev/null; wait
```

```
length 9050
length 9000
length 8980
```

### 37. on leaf1 (shell, exit 0)

```
config interface mtu Ethernet0 9000
```

```

```

### 38. on leaf1 (shell, exit 0)

```
config interface mtu Ethernet4 9000
```

```

```

### 39. on gpu2 (shell, exit 1)

```
ping -c 3 -W 2 -M do -s 8972 192.168.100.14
```

```
PING 192.168.100.14 (192.168.100.14) 8972(9000) bytes of data.
From 192.168.100.14 icmp_seq=1 Frag needed and DF set (mtu = 8950)
ping: local error: message too long, mtu=8950
ping: local error: message too long, mtu=8950

--- 192.168.100.14 ping statistics ---
3 packets transmitted, 0 received, +3 errors, 100% packet loss, time 2025ms
```

### 40. on gpu2 (shell, exit 0)

```
ping -c 2 -W 2 -M do -s 8922 192.168.100.14
```

```
PING 192.168.100.14 (192.168.100.14) 8922(8950) bytes of data.
8930 bytes from 192.168.100.14: icmp_seq=1 ttl=64 time=0.564 ms
8930 bytes from 192.168.100.14: icmp_seq=2 ttl=64 time=0.546 ms

--- 192.168.100.14 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1055ms
rtt min/avg/max/mdev = 0.546/0.555/0.564/0.009 ms
```

### 41. on leaf1 (shell, exit 0)

```
config interface mtu Ethernet0 9100
```

```

```

### 42. on leaf1 (shell, exit 0)

```
config interface mtu Ethernet4 9100
```

```

```

## Promises

- PASS: leaf1 VTEP source is its loopback
- PASS: leaf1 maps VLAN 100 to VNI 10100
- PASS: leaf2 maps VLAN 100 to VNI 10100
- PASS: EVPN sessions up to both spines
- PASS: type 3 route from leaf2
- PASS: flood list has leaf2, head-end replication
- PASS: gpu2 reaches gpu4 over the overlay
- PASS: replies come back with TTL 64
- PASS: gpu4's MAC is remote behind leaf2
- PASS: gpu2's MAC is local on Ethernet12
- PASS: type 2 MAC routes
- PASS: capture shows VNI 10100
- PASS: outer packet is 134 bytes
- PASS: inner packet is 84 bytes
- PASS: 1500-byte packet crosses the overlay
- PASS: 9000-byte packet is lost
- PASS: and nothing says why
- PASS: uplink MTU is 9100
- PASS: vtep-100 MTU is 1500
- PASS: 9000-byte packet crosses after the fix
- PASS: outer packet is 9050 bytes
- PASS: with a 9000 underlay the host is told mtu 8950
- PASS: 8950-byte packet still crosses

## Underlay after the lab

```
PING 10.10.3.11 (10.10.3.11) 56(84) bytes of data.
64 bytes from 10.10.3.11: icmp_seq=1 ttl=61 time=0.629 ms
64 bytes from 10.10.3.11: icmp_seq=2 ttl=61 time=0.422 ms

--- 10.10.3.11 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1009ms
rtt min/avg/max/mdev = 0.422/0.525/0.629/0.103 ms
10.0.1.0        4      65100        19        21        3    0    0 00:00:45            2        4 spine1
10.0.2.0        4      65100        19        21        3    0    0 00:00:45            2        4 spine2

Total number of neighbors 2
```

- PASS: gpu1 still reaches gpu3
- PASS: leaf1's BGP sessions still up
Lab 06 behaved as written.
