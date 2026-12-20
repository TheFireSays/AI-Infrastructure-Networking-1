# Lab 02 test

Every tagged command from the README, in order.

### 1. `ip link show eth1` on gpu1 (exit 0)

```
22: eth1@if23: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 9000 qdisc noqueue state UP mode DEFAULT group default 
    link/ether aa:c1:ab:26:98:23 brd ff:ff:ff:ff:ff:ff link-netnsid 1
    altname clab-o-7a2bcfd0afa48e8c
```

### 2. `show interfaces status Ethernet0` on leaf1 (exit 0)

```
  Interface        Lanes    Speed    MTU    FEC         Alias    Vlan    Oper    Admin    Type    Asym PFC
-----------  -----------  -------  -----  -----  ------------  ------  ------  -------  ------  ----------
  Ethernet0  25,26,27,28      10G   9100    N/A  fortyGigE0/0  routed      up       up     N/A         N/A
```

### 3. `show interfaces status Ethernet8` on leaf1 (exit 0)

```
  Interface        Lanes    Speed    MTU    FEC         Alias    Vlan    Oper    Admin    Type    Asym PFC
-----------  -----------  -------  -----  -----  ------------  ------  ------  -------  ------  ----------
  Ethernet8  33,34,35,36      10G   9100    N/A  fortyGigE0/8  routed      up       up     N/A         N/A
```

### 4. `ping -c 2 -M do -s 8972 10.10.3.11` on gpu1 (exit 0)

```
PING 10.10.3.11 (10.10.3.11) 8972(9000) bytes of data.
8980 bytes from 10.10.3.11: icmp_seq=1 ttl=61 time=0.712 ms
8980 bytes from 10.10.3.11: icmp_seq=2 ttl=61 time=0.523 ms

--- 10.10.3.11 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1017ms
rtt min/avg/max/mdev = 0.523/0.617/0.712/0.094 ms
```

### 5. `ping -c 2 -M do -s 8973 10.10.3.11` on gpu1 (exit 1)

```
PING 10.10.3.11 (10.10.3.11) 8973(9001) bytes of data.
ping: local error: message too long, mtu=9000
ping: local error: message too long, mtu=9000

--- 10.10.3.11 ping statistics ---
2 packets transmitted, 0 received, +2 errors, 100% packet loss, time 1059ms
```

### 6. `config interface mtu Ethernet8 1500` on leaf2 (exit 0)

```

```

### 7. `show interfaces status Ethernet8` on leaf2 (exit 0)

```
  Interface        Lanes    Speed    MTU    FEC         Alias    Vlan    Oper    Admin    Type    Asym PFC
-----------  -----------  -------  -----  -----  ------------  ------  ------  -------  ------  ----------
  Ethernet8  33,34,35,36      10G   1500    N/A  fortyGigE0/8  routed      up       up     N/A         N/A
```

### 8. `ip link set eth1 mtu 1500` on gpu3 (exit 0)

```

```

### 9. `ping -c 3 -M do -s 8972 10.10.3.11` on gpu1 (exit 1)

```
PING 10.10.3.11 (10.10.3.11) 8972(9000) bytes of data.
From 10.0.2.3 icmp_seq=1 Frag needed and DF set (mtu = 1500)
ping: local error: message too long, mtu=1500
ping: local error: message too long, mtu=1500

--- 10.10.3.11 ping statistics ---
3 packets transmitted, 0 received, +3 errors, 100% packet loss, time 2049ms
```

### 10. `ip route get 10.10.3.11` on gpu1 (exit 0)

```
10.10.3.11 via 10.10.1.1 dev eth1 src 10.10.1.11 uid 0 
    cache expires 596sec mtu 1500 
```

### 11. `tracepath -n 10.10.3.11` on gpu1 (exit 0)

```
 1?: [LOCALHOST]                      pmtu 1500
 1:  10.10.1.1                                             0.190ms 
 1:  10.10.1.1                                             0.051ms 
 2:  10.0.2.0                                              0.200ms 
 3:  10.0.2.3                                              0.260ms 
 4:  10.10.3.11                                            0.262ms reached
     Resume: pmtu 1500 hops 4 back 4 
```

### 12. `ip route flush cache` on gpu1 (exit 0)

```

```

### 13. `ping -c 3 -M dont -s 8972 10.10.3.11` on gpu1 (exit 0)

```
PING 10.10.3.11 (10.10.3.11) 8972(9000) bytes of data.
8980 bytes from 10.10.3.11: icmp_seq=1 ttl=61 time=0.630 ms
8980 bytes from 10.10.3.11: icmp_seq=2 ttl=61 time=0.747 ms
8980 bytes from 10.10.3.11: icmp_seq=3 ttl=61 time=0.906 ms

--- 10.10.3.11 ping statistics ---
3 packets transmitted, 3 received, 0% packet loss, time 2070ms
rtt min/avg/max/mdev = 0.630/0.761/0.906/0.113 ms
```

### 14. `config interface mtu Ethernet8 9100` on leaf2 (exit 0)

```

```

### 15. `ip link set eth1 mtu 9000` on gpu3 (exit 0)

```

```

### 16. `config interface mtu Ethernet0 1500` on leaf1 (exit 0)

```

```

### 17. `vtysh -c 'show bgp summary'` on leaf1 (exit 0)

```

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 11
RIB entries 15, using 1920 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65100         6         7       11    0    0 00:00:25            4        8 spine1
10.0.2.0        4      65100         6         7       11    0    0 00:00:56            4        8 spine2

Total number of neighbors 2
```

### 18. `ping -c 2 -M do -s 1472 10.0.1.0` on leaf1 (exit 0)

```
PING 10.0.1.0 (10.0.1.0) 1472(1500) bytes of data.
1480 bytes from 10.0.1.0: icmp_seq=1 ttl=64 time=0.262 ms
1480 bytes from 10.0.1.0: icmp_seq=2 ttl=64 time=0.199 ms

--- 10.0.1.0 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1027ms
rtt min/avg/max/mdev = 0.199/0.230/0.262/0.031 ms
```

### 19. `ping -c 3 -M do -s 4000 10.0.1.1` on spine1 (exit 1)

```
PING 10.0.1.1 (10.0.1.1) 4000(4028) bytes of data.

--- 10.0.1.1 ping statistics ---
3 packets transmitted, 0 received, 100% packet loss, time 2082ms
```

### 20. `show interfaces status Ethernet0` on leaf1 (exit 0)

```
  Interface        Lanes    Speed    MTU    FEC         Alias    Vlan    Oper    Admin    Type    Asym PFC
-----------  -----------  -------  -----  -----  ------------  ------  ------  -------  ------  ----------
  Ethernet0  25,26,27,28      10G   1500    N/A  fortyGigE0/0  routed      up       up     N/A         N/A
```

### 21. `show interfaces status Ethernet0` on spine1 (exit 0)

```
  Interface        Lanes    Speed    MTU    FEC         Alias    Vlan    Oper    Admin    Type    Asym PFC
-----------  -----------  -------  -----  -----  ------------  ------  ------  -------  ------  ----------
  Ethernet0  25,26,27,28      10G   9100    N/A  fortyGigE0/0  routed      up       up     N/A         N/A
```

### 22. `config interface mtu Ethernet0 9100` on leaf1 (exit 0)

```

```

## Promises

- PASS: gpu1 has MTU 9000
- PASS: leaf1 Ethernet0 shows 9100
- PASS: leaf1 Ethernet8 shows 9100
- PASS: 8972-byte DF ping crosses the fabric
- PASS: 8973 fails locally on gpu1
- PASS: leaf2 Ethernet8 shows 1500
- PASS: leaf2 sends frag needed
- PASS: frag needed comes from a leaf2 uplink address
- PASS: later pings fail locally with mtu=1500
- PASS: gpu1 caches path MTU 1500
- PASS: tracepath reports pmtu 1500
- PASS: DF-clear jumbo ping gets replies
- PASS: BGP summary lists spine1
- PASS: BGP to spine1 still Established with the mismatch
- PASS: 1472-byte ping leaf1 to spine1 works
- PASS: 4000-byte ping spine1 to leaf1 silently lost
- PASS: spine1 gets no error message
- PASS: leaf1 Ethernet0 shows 1500 during the mismatch
- PASS: spine1 Ethernet0 shows 9100

## After: make check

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


Extra, not promised: leaf1 counters during nothing in particular
```
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U       22       N/A        N/A         0         4         0       33       N/A        N/A         0         0         0
  Ethernet4        U       63       N/A        N/A         0         0         0       54       N/A        N/A         0         0         0
```

Lab 02 behaved as written.
