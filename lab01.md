# Lab 01 test

## Before: make check on blank switches (should fail)

```
Waiting for BGP (up to 15 seconds)...
FAIL  leaf1 has 0 of 2 BGP sessions up
FAIL  leaf2 has 0 of 2 BGP sessions up
FAIL  spine1 has 0 of 2 BGP sessions up
FAIL  spine2 has 0 of 2 BGP sessions up
FAIL  gpu1 cannot reach gpu2 (10.10.2.11)
FAIL  gpu1 cannot reach gpu3 (10.10.3.11)
FAIL  gpu1 cannot reach gpu4 (10.10.4.11)
FAIL  gpu2 cannot reach gpu3 (10.10.3.11)
FAIL  leaf1 has 0 path(s) to gpu3's subnet, expected 2
Some checks failed.
```

## Before: leaf1 ports and addresses

```
  Interface            Lanes    Speed    MTU    FEC           Alias    Vlan    Oper    Admin    Type    Asym PFC
-----------  ---------------  -------  -----  -----  --------------  ------  ------  -------  ------  ----------
  Ethernet0      25,26,27,28     100G   9100    N/A    fortyGigE0/0  routed    down     down     N/A         N/A
  Ethernet4      29,30,31,32     100G   9100    N/A    fortyGigE0/4  routed    down     down     N/A         N/A
  Ethernet8      33,34,35,36     100G   9100    N/A    fortyGigE0/8  routed    down     down     N/A         N/A
 Ethernet12      37,38,39,40     100G   9100    N/A   fortyGigE0/12  routed    down     down     N/A         N/A
 Ethernet16      45,46,47,48     100G   9100    N/A   fortyGigE0/16  routed    down     down     N/A         N/A
 Ethernet20      41,42,43,44     100G   9100    N/A   fortyGigE0/20  routed    down     down     N/A         N/A
 Ethernet24          1,2,3,4     100G   9100    N/A   fortyGigE0/24  routed    down     down     N/A         N/A
 Ethernet28          5,6,7,8     100G   9100    N/A   fortyGigE0/28  routed    down     down     N/A         N/A
 Ethernet32      13,14,15,16     100G   9100    N/A   fortyGigE0/32  routed    down     down     N/A         N/A
 Ethernet36       9,10,11,12     100G   9100    N/A   fortyGigE0/36  routed    down     down     N/A         N/A
 Ethernet40      17,18,19,20     100G   9100    N/A   fortyGigE0/40  routed    down     down     N/A         N/A
 Ethernet44      21,22,23,24     100G   9100    N/A   fortyGigE0/44  routed    down     down     N/A         N/A
 Ethernet48      53,54,55,56     100G   9100    N/A   fortyGigE0/48  routed    down     down     N/A         N/A
 Ethernet52      49,50,51,52     100G   9100    N/A   fortyGigE0/52  routed    down     down     N/A         N/A
 Ethernet56      57,58,59,60     100G   9100    N/A   fortyGigE0/56  routed    down     down     N/A         N/A
 Ethernet60      61,62,63,64     100G   9100    N/A   fortyGigE0/60  routed    down     down     N/A         N/A
 Ethernet64      69,70,71,72     100G   9100    N/A   fortyGigE0/64  routed    down     down     N/A         N/A
 Ethernet68      65,66,67,68     100G   9100    N/A   fortyGigE0/68  routed    down     down     N/A         N/A
 Ethernet72      73,74,75,76     100G   9100    N/A   fortyGigE0/72  routed    down     down     N/A         N/A
 Ethernet76      77,78,79,80     100G   9100    N/A   fortyGigE0/76  routed    down     down     N/A         N/A
 Ethernet80  109,110,111,112     100G   9100    N/A   fortyGigE0/80  routed    down     down     N/A         N/A
 Ethernet84  105,106,107,108     100G   9100    N/A   fortyGigE0/84  routed    down     down     N/A         N/A
 Ethernet88  113,114,115,116     100G   9100    N/A   fortyGigE0/88  routed    down     down     N/A         N/A
 Ethernet92  117,118,119,120     100G   9100    N/A   fortyGigE0/92  routed    down     down     N/A         N/A
 Ethernet96  125,126,127,128     100G   9100    N/A   fortyGigE0/96  routed    down     down     N/A         N/A
Ethernet100  121,122,123,124     100G   9100    N/A  fortyGigE0/100  routed    down     down     N/A         N/A
Ethernet104      81,82,83,84     100G   9100    N/A  fortyGigE0/104  routed    down     down     N/A         N/A
Ethernet108      85,86,87,88     100G   9100    N/A  fortyGigE0/108  routed    down     down     N/A         N/A
Ethernet112      93,94,95,96     100G   9100    N/A  fortyGigE0/112  routed    down     down     N/A         N/A
Ethernet116      89,90,91,92     100G   9100    N/A  fortyGigE0/116  routed    down     down     N/A         N/A
Ethernet120  101,102,103,104     100G   9100    N/A  fortyGigE0/120  routed    down     down     N/A         N/A
Ethernet124     97,98,99,100     100G   9100    N/A  fortyGigE0/124  routed    down     down     N/A         N/A
Interface    Master    IPv4 address/mask    Admin/Oper    BGP Neighbor    Neighbor IP
-----------  --------  -------------------  ------------  --------------  -------------
eth0                   172.20.20.2/24       up/up         N/A             N/A
lo                     127.0.0.1/8          up/up         N/A             N/A
```

## The README's blocks, run on leaf1

### `config loopback add Loopback0` on leaf1

exit code: 0

```

```

### `config interface ip add Loopback0 10.255.0.11/32` on leaf1

exit code: 0

```

```

### `config interface ip add Ethernet0 10.0.1.1/31` on leaf1

exit code: 0

```

```

### `config interface ip add Ethernet4 10.0.2.1/31` on leaf1

exit code: 0

```

```

### `config interface ip add Ethernet8 10.10.1.1/24` on leaf1

exit code: 0

```

```

### `config interface ip add Ethernet12 10.10.2.1/24` on leaf1

exit code: 0

```

```

### `config interface startup Ethernet0` on leaf1

exit code: 0

```

```

### `config interface startup Ethernet4` on leaf1

exit code: 0

```

```

### `config interface startup Ethernet8` on leaf1

exit code: 0

```

```

### `config interface startup Ethernet12` on leaf1

exit code: 0

```

```

### vtysh on leaf1

```

Hello, this is FRRouting (version 10.4.1).
Copyright 1996-2005 Kunihiro Ishiguro, et al.

leaf1# configure terminal
leaf1(config)# router bgp 65101
leaf1(config-router)#  bgp router-id 10.255.0.11
leaf1(config-router)#  no bgp ebgp-requires-policy
leaf1(config-router)#  neighbor 10.0.1.0 remote-as 65100
leaf1(config-router)#  neighbor 10.0.1.0 description spine1
leaf1(config-router)#  neighbor 10.0.2.0 remote-as 65100
leaf1(config-router)#  neighbor 10.0.2.0 description spine2
leaf1(config-router)#  address-family ipv4 unicast
leaf1(config-router-af)#   network 10.255.0.11/32
leaf1(config-router-af)#   network 10.10.1.0/24
leaf1(config-router-af)#   network 10.10.2.0/24
leaf1(config-router-af)#   maximum-paths 8
leaf1(config-router-af)#  exit-address-family
leaf1(config-router)# end
leaf1# write memory
Note: this version of vtysh never writes vtysh.conf

Warning: attempting direct configuration write without watchfrr.
File permissions and ownership may be incorrect, or write may fail.

Building Configuration...
Integrated configuration saved to /etc/frr/frr.conf
[OK]
leaf1# 
```
exit code: 0

### `config save -y` on leaf1

exit code: 0

```
Running command: /usr/local/bin/sonic-cfggen -d --print-data > /etc/sonic/config_db.json
```

## Part 2 checks on leaf1

```
Interface    Master    IPv4 address/mask    Admin/Oper    BGP Neighbor    Neighbor IP
-----------  --------  -------------------  ------------  --------------  -------------
Ethernet0              10.0.1.1/31          up/up         N/A             N/A
Ethernet4              10.0.2.1/31          up/up         N/A             N/A
Ethernet8              10.10.1.1/24         up/up         N/A             N/A
Ethernet12             10.10.2.1/24         up/up         N/A             N/A
Loopback0              10.255.0.11/32       up/up         N/A             N/A
eth0                   172.20.20.2/24       up/up         N/A             N/A
lo                     127.0.0.1/8          up/up         N/A             N/A
  Interface            Lanes    Speed    MTU    FEC           Alias    Vlan    Oper    Admin    Type    Asym PFC
-----------  ---------------  -------  -----  -----  --------------  ------  ------  -------  ------  ----------
  Ethernet0      25,26,27,28     100G   9100    N/A    fortyGigE0/0  routed    down       up     N/A         N/A
  Ethernet4      29,30,31,32     100G   9100    N/A    fortyGigE0/4  routed    down       up     N/A         N/A
  Ethernet8      33,34,35,36      10G   9100    N/A    fortyGigE0/8  routed      up       up     N/A         N/A
 Ethernet12      37,38,39,40      10G   9100    N/A   fortyGigE0/12  routed      up       up     N/A         N/A
 Ethernet16      45,46,47,48     100G   9100    N/A   fortyGigE0/16  routed    down     down     N/A         N/A
 Ethernet20      41,42,43,44     100G   9100    N/A   fortyGigE0/20  routed    down     down     N/A         N/A
 Ethernet24          1,2,3,4     100G   9100    N/A   fortyGigE0/24  routed    down     down     N/A         N/A
 Ethernet28          5,6,7,8     100G   9100    N/A   fortyGigE0/28  routed    down     down     N/A         N/A
 Ethernet32      13,14,15,16     100G   9100    N/A   fortyGigE0/32  routed    down     down     N/A         N/A
 Ethernet36       9,10,11,12     100G   9100    N/A   fortyGigE0/36  routed    down     down     N/A         N/A
 Ethernet40      17,18,19,20     100G   9100    N/A   fortyGigE0/40  routed    down     down     N/A         N/A
 Ethernet44      21,22,23,24     100G   9100    N/A   fortyGigE0/44  routed    down     down     N/A         N/A
 Ethernet48      53,54,55,56     100G   9100    N/A   fortyGigE0/48  routed    down     down     N/A         N/A
 Ethernet52      49,50,51,52     100G   9100    N/A   fortyGigE0/52  routed    down     down     N/A         N/A
 Ethernet56      57,58,59,60     100G   9100    N/A   fortyGigE0/56  routed    down     down     N/A         N/A
 Ethernet60      61,62,63,64     100G   9100    N/A   fortyGigE0/60  routed    down     down     N/A         N/A
 Ethernet64      69,70,71,72     100G   9100    N/A   fortyGigE0/64  routed    down     down     N/A         N/A
 Ethernet68      65,66,67,68     100G   9100    N/A   fortyGigE0/68  routed    down     down     N/A         N/A
 Ethernet72      73,74,75,76     100G   9100    N/A   fortyGigE0/72  routed    down     down     N/A         N/A
 Ethernet76      77,78,79,80     100G   9100    N/A   fortyGigE0/76  routed    down     down     N/A         N/A
 Ethernet80  109,110,111,112     100G   9100    N/A   fortyGigE0/80  routed    down     down     N/A         N/A
 Ethernet84  105,106,107,108     100G   9100    N/A   fortyGigE0/84  routed    down     down     N/A         N/A
 Ethernet88  113,114,115,116     100G   9100    N/A   fortyGigE0/88  routed    down     down     N/A         N/A
 Ethernet92  117,118,119,120     100G   9100    N/A   fortyGigE0/92  routed    down     down     N/A         N/A
 Ethernet96  125,126,127,128     100G   9100    N/A   fortyGigE0/96  routed    down     down     N/A         N/A
Ethernet100  121,122,123,124     100G   9100    N/A  fortyGigE0/100  routed    down     down     N/A         N/A
Ethernet104      81,82,83,84     100G   9100    N/A  fortyGigE0/104  routed    down     down     N/A         N/A
Ethernet108      85,86,87,88     100G   9100    N/A  fortyGigE0/108  routed    down     down     N/A         N/A
Ethernet112      93,94,95,96     100G   9100    N/A  fortyGigE0/112  routed    down     down     N/A         N/A
Ethernet116      89,90,91,92     100G   9100    N/A  fortyGigE0/116  routed    down     down     N/A         N/A
Ethernet120  101,102,103,104     100G   9100    N/A  fortyGigE0/120  routed    down     down     N/A         N/A
Ethernet124     97,98,99,100     100G   9100    N/A  fortyGigE0/124  routed    down     down     N/A         N/A
```

### ping gpu1 (should work)

```
PING 10.10.1.11 (10.10.1.11) 56(84) bytes of data.
64 bytes from 10.10.1.11: icmp_seq=1 ttl=64 time=0.230 ms
64 bytes from 10.10.1.11: icmp_seq=2 ttl=64 time=0.078 ms
64 bytes from 10.10.1.11: icmp_seq=3 ttl=64 time=0.319 ms

--- 10.10.1.11 ping statistics ---
3 packets transmitted, 3 received, 0% packet loss, time 2040ms
rtt min/avg/max/mdev = 0.078/0.209/0.319/0.099 ms
```

### ping spine1 (should fail, spine1 is still blank)

```
PING 10.0.1.0 (10.0.1.0) 56(84) bytes of data.
From 10.0.1.1 icmp_seq=1 Destination Host Unreachable

--- 10.0.1.0 ping statistics ---
3 packets transmitted, 0 received, +1 errors, 100% packet loss, time 2085ms
pipe 2
```

### BGP before the spines are configured

```

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 3
RIB entries 5, using 640 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65100         0         0        0    0    0    never       Active        0 spine1
10.0.2.0        4      65100         0         0        0    0    0    never       Active        0 spine2

Total number of neighbors 2
```

## The other three switches, from the answer key

### spine1

```
Building Configuration...
Integrated configuration saved to /etc/frr/frr.conf
[OK]
spine1# 
Running command: /usr/local/bin/sonic-cfggen -d --print-data > /etc/sonic/config_db.json
```

### spine2

```
Building Configuration...
Integrated configuration saved to /etc/frr/frr.conf
[OK]
spine2# 
Running command: /usr/local/bin/sonic-cfggen -d --print-data > /etc/sonic/config_db.json
```

### leaf2

```
Building Configuration...
Integrated configuration saved to /etc/frr/frr.conf
[OK]
leaf2# 
Running command: /usr/local/bin/sonic-cfggen -d --print-data > /etc/sonic/config_db.json
```

## spine1 route to gpu1's subnet

```
Routing entry for 10.10.1.0/24
  Known via "bgp", distance 20, metric 0, best
  Last update 00:00:35 ago
  * 10.0.1.1, via Ethernet0, weight 1

```

## After: make check (should pass)

```
Waiting for BGP (up to 300 seconds)...
PASS  leaf1 has 2 BGP sessions up
PASS  leaf2 has 2 BGP sessions up
PASS  spine1 has 2 BGP sessions up
PASS  spine2 has 2 BGP sessions up
PASS  gpu1 reaches gpu2 (10.10.2.11)
PASS  gpu1 reaches gpu3 (10.10.3.11)
PASS  gpu1 reaches gpu4 (10.10.4.11)
PASS  gpu2 reaches gpu3 (10.10.3.11)
PASS  leaf1 has 2 equal-cost paths to gpu3's subnet (ECMP)
All checks passed.
```

Lab 01 behaved as written.
