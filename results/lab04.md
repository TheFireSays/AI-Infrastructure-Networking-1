# Lab 04 test

Every tagged command from the README, in order.

### 1. on leaf1 (shell, exit 0)

```
vtysh -c 'show ip route 10.10.3.0/24'
```

```
Routing entry for 10.10.3.0/24
  Known via "bgp", distance 20, metric 0, best
  Last update 00:00:09 ago
  * 10.0.1.0, via Ethernet0, weight 1
  * 10.0.2.0, via Ethernet4, weight 1
```

### 2. on leaf1 (shell, exit 0)

```
ip route show 10.10.3.0/24
```

```
10.10.3.0/24 nhid 36 proto bgp metric 20 
	nexthop via 10.0.1.0 dev Ethernet0 weight 1 
	nexthop via 10.0.2.0 dev Ethernet4 weight 1 
```

### 3. on leaf1 (vtysh, exit 0)

```
configure terminal
router bgp 65101
 address-family ipv4 unicast
  maximum-paths 1
end
```

```

Hello, this is FRRouting (version 10.4.1).
Copyright 1996-2005 Kunihiro Ishiguro, et al.

leaf1# configure terminal
leaf1(config)# router bgp 65101
leaf1(config-router)#  address-family ipv4 unicast
leaf1(config-router-af)#   maximum-paths 1
leaf1(config-router-af)# end
leaf1# 
```

### 4. on leaf1 (shell, exit 0)

```
vtysh -c 'show ip route 10.10.3.0/24'
```

```
Routing entry for 10.10.3.0/24
  Known via "bgp", distance 20, metric 0, best
  Last update 00:00:04 ago
  * 10.0.1.0, via Ethernet0, weight 1
```

### 5. on leaf1 (vtysh, exit 0)

```
configure terminal
router bgp 65101
 address-family ipv4 unicast
  maximum-paths 8
end
```

```

Hello, this is FRRouting (version 10.4.1).
Copyright 1996-2005 Kunihiro Ishiguro, et al.

leaf1# configure terminal
leaf1(config)# router bgp 65101
leaf1(config-router)#  address-family ipv4 unicast
leaf1(config-router-af)#   maximum-paths 8
leaf1(config-router-af)# end
leaf1# 
```

### 6. on leaf1 (shell, exit 0)

```
vtysh -c 'show ip route 10.10.3.0/24'
```

```
Routing entry for 10.10.3.0/24
  Known via "bgp", distance 20, metric 0, best
  Last update 00:00:04 ago
  * 10.0.1.0, via Ethernet0, weight 1
  * 10.0.2.0, via Ethernet4, weight 1
```

### 7. on gpu3 (shell, exit 0)

```
iperf3 -s -D
```

```

```

### 8. on leaf1 (shell, exit 0)

```
sonic-clear counters
```

```
Cleared counters
```

### 9. on gpu1 (shell, exit 0)

```
iperf3 -c 10.10.3.11 -b 100M -t 6
```

```
Connecting to host 10.10.3.11, port 5201
[  5] local 10.10.1.11 port 46024 connected to 10.10.3.11 port 5201
[ ID] Interval           Transfer     Bitrate         Retr  Cwnd
[  5]   0.00-1.00   sec  12.0 MBytes   101 Mbits/sec    0    210 KBytes       
[  5]   1.00-2.00   sec  11.9 MBytes  99.6 Mbits/sec    0    210 KBytes       
[  5]   2.00-3.00   sec  12.0 MBytes   101 Mbits/sec    0    210 KBytes       
[  5]   3.00-4.00   sec  11.9 MBytes  99.6 Mbits/sec    0    210 KBytes       
[  5]   4.00-5.00   sec  11.9 MBytes  99.6 Mbits/sec    0    210 KBytes       
[  5]   5.00-6.00   sec  12.0 MBytes   101 Mbits/sec    0    210 KBytes       
- - - - - - - - - - - - - - - - - - - - - - - - -
[ ID] Interval           Transfer     Bitrate         Retr
[  5]   0.00-6.00   sec  71.6 MBytes   100 Mbits/sec    0             sender
[  5]   0.00-6.04   sec  71.6 MBytes  99.5 Mbits/sec                  receiver

iperf Done.
```

### 10. on leaf1 (shell, exit 0)

```
show interfaces counters
```

```
Last cached time was 2026-12-20T02:58:54.913380
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U        1       N/A        N/A         0         0         0        1       N/A        N/A         0         0         0
  Ethernet4        U    3,592       N/A        N/A         0         0         0    8,621       N/A        N/A         0         0         0
  Ethernet8        U    8,619       N/A        N/A         0         0         0    3,591       N/A        N/A         0         0         0
 Ethernet12        U        1       N/A        N/A         0         0         0        1       N/A        N/A         0         0         0
 Ethernet16        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet20        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet24        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet28        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet32        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet36        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet40        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet44        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet48        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet52        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet56        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet60        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet64        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet68        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet72        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet76        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet80        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet84        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet88        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet92        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet96        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet100        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet104        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet108        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet112        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet116        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet120        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet124        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
```

### 11. on leaf1 (shell, exit 0)

```
sonic-clear counters
```

```
Cleared counters
```

### 12. on gpu1 (shell, exit 0)

```
iperf3 -c 10.10.3.11 -P 16 -b 10M -t 6
```

```
Connecting to host 10.10.3.11, port 5201
[  5] local 10.10.1.11 port 36458 connected to 10.10.3.11 port 5201
[  7] local 10.10.1.11 port 36462 connected to 10.10.3.11 port 5201
[  9] local 10.10.1.11 port 36468 connected to 10.10.3.11 port 5201
[ 11] local 10.10.1.11 port 36484 connected to 10.10.3.11 port 5201
[ 13] local 10.10.1.11 port 36500 connected to 10.10.3.11 port 5201
[ 15] local 10.10.1.11 port 36502 connected to 10.10.3.11 port 5201
[ 17] local 10.10.1.11 port 36514 connected to 10.10.3.11 port 5201
[ 19] local 10.10.1.11 port 36526 connected to 10.10.3.11 port 5201
[ 21] local 10.10.1.11 port 36536 connected to 10.10.3.11 port 5201
[ 23] local 10.10.1.11 port 36540 connected to 10.10.3.11 port 5201
[ 25] local 10.10.1.11 port 36554 connected to 10.10.3.11 port 5201
[ 27] local 10.10.1.11 port 36560 connected to 10.10.3.11 port 5201
[ 29] local 10.10.1.11 port 36564 connected to 10.10.3.11 port 5201
[ 31] local 10.10.1.11 port 36570 connected to 10.10.3.11 port 5201
[ 33] local 10.10.1.11 port 36578 connected to 10.10.3.11 port 5201
[ 35] local 10.10.1.11 port 36582 connected to 10.10.3.11 port 5201
[ ID] Interval           Transfer     Bitrate         Retr  Cwnd
[  5]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[  7]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[  9]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    271 KBytes       
[ 11]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    236 KBytes       
[ 13]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    236 KBytes       
[ 15]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    140 KBytes       
[ 17]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    262 KBytes       
[ 19]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    262 KBytes       
[ 21]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   19   78.6 KBytes       
[ 23]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   36   26.2 KBytes       
[ 25]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   27   43.7 KBytes       
[ 27]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   38   26.2 KBytes       
[ 29]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   37   26.2 KBytes       
[ 31]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   46   26.2 KBytes       
[ 33]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   41   52.4 KBytes       
[ 35]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   35   26.2 KBytes       
[SUM]   0.00-1.00   sec  20.0 MBytes   168 Mbits/sec  285             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[  7]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[  9]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    271 KBytes       
[ 11]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    236 KBytes       
[ 13]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    236 KBytes       
[ 15]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    9    140 KBytes       
[ 17]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   10    184 KBytes       
[ 19]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 21]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    1   87.4 KBytes       
[ 23]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    8   43.7 KBytes       
[ 25]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   13   35.0 KBytes       
[ 27]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   13   35.0 KBytes       
[ 29]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   12   43.7 KBytes       
[ 31]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   15   35.0 KBytes       
[ 33]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   18   35.0 KBytes       
[ 35]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   12   43.7 KBytes       
[SUM]   1.00-2.00   sec  20.0 MBytes   168 Mbits/sec  111             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    157 KBytes       
[  7]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    157 KBytes       
[  9]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    271 KBytes       
[ 11]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    236 KBytes       
[ 13]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    236 KBytes       
[ 15]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   15   69.9 KBytes       
[ 17]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   26   61.2 KBytes       
[ 19]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   24   61.2 KBytes       
[ 21]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   16   52.4 KBytes       
[ 23]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   10   61.2 KBytes       
[ 25]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   16   43.7 KBytes       
[ 27]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   14   52.4 KBytes       
[ 29]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   14   43.7 KBytes       
[ 31]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   17   43.7 KBytes       
[ 33]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   12   52.4 KBytes       
[ 35]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   18   43.7 KBytes       
[SUM]   2.00-3.00   sec  18.0 MBytes   151 Mbits/sec  182             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[  7]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[  9]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    271 KBytes       
[ 11]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    236 KBytes       
[ 13]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    236 KBytes       
[ 15]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    6   96.1 KBytes       
[ 17]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   16   52.4 KBytes       
[ 19]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   18   43.7 KBytes       
[ 21]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   12   69.9 KBytes       
[ 23]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   14   43.7 KBytes       
[ 25]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   14   69.9 KBytes       
[ 27]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    9   52.4 KBytes       
[ 29]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   10   78.6 KBytes       
[ 31]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   14   69.9 KBytes       
[ 33]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   12   69.9 KBytes       
[ 35]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   17   43.7 KBytes       
[SUM]   3.00-4.00   sec  20.0 MBytes   168 Mbits/sec  142             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    157 KBytes       
[  7]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    157 KBytes       
[  9]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    271 KBytes       
[ 11]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    236 KBytes       
[ 13]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    236 KBytes       
[ 15]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    131 KBytes       
[ 17]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    114 KBytes       
[ 19]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    9   78.6 KBytes       
[ 21]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    6   87.4 KBytes       
[ 23]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    2   52.4 KBytes       
[ 25]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   12   43.7 KBytes       
[ 27]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   15   43.7 KBytes       
[ 29]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   16   26.2 KBytes       
[ 31]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   22   26.2 KBytes       
[ 33]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   21   26.2 KBytes       
[ 35]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   18   26.2 KBytes       
[SUM]   4.00-5.00   sec  18.0 MBytes   151 Mbits/sec  121             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[  7]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[  9]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    271 KBytes       
[ 11]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    236 KBytes       
[ 13]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    236 KBytes       
[ 15]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    5    105 KBytes       
[ 17]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    7   69.9 KBytes       
[ 19]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   10   43.7 KBytes       
[ 21]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   20   69.9 KBytes       
[ 23]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   10   52.4 KBytes       
[ 25]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   19   35.0 KBytes       
[ 27]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   24   17.5 KBytes       
[ 29]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   22   26.2 KBytes       
[ 31]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   24   26.2 KBytes       
[ 33]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   13   26.2 KBytes       
[ 35]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   17   26.2 KBytes       
[SUM]   5.00-6.00   sec  20.0 MBytes   168 Mbits/sec  171             
- - - - - - - - - - - - - - - - - - - - - - - - -
[ ID] Interval           Transfer     Bitrate         Retr
[  5]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    0             sender
[  5]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[  7]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    0             sender
[  7]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[  9]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    1             sender
[  9]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 11]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    1             sender
[ 11]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 13]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    1             sender
[ 13]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 15]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   36             sender
[ 15]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 17]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   60             sender
[ 17]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 19]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   62             sender
[ 19]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 21]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   74             sender
[ 21]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 23]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   80             sender
[ 23]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 25]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  101             sender
[ 25]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 27]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  113             sender
[ 27]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 29]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  111             sender
[ 29]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 31]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  138             sender
[ 31]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 33]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  117             sender
[ 33]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 35]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  117             sender
[ 35]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[SUM]   0.00-6.00   sec   116 MBytes   162 Mbits/sec  1012             sender
[SUM]   0.00-6.02   sec   116 MBytes   162 Mbits/sec                  receiver

iperf Done.
```

### 13. on leaf1 (shell, exit 0)

```
show interfaces counters
```

```
Last cached time was 2026-12-20T02:59:08.275527
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
  Ethernet4        U    6,712       N/A        N/A         0         0         0   14,368       N/A        N/A         0         0         0
  Ethernet8        U   14,369       N/A        N/A         0         0         0    6,712       N/A        N/A         0         0         0
 Ethernet12        U        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet16        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet20        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet24        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet28        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet32        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet36        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet40        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet44        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet48        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet52        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet56        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet60        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet64        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet68        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet72        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet76        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet80        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet84        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet88        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet92        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet96        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet100        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet104        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet108        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet112        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet116        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet120        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet124        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
```

### 14. on leaf1 (shell, exit 0)

```
sysctl net.ipv4.fib_multipath_hash_policy
```

```
net.ipv4.fib_multipath_hash_policy = 0
```

### 15. on leaf1 (shell, exit 0)

```
sysctl -w net.ipv4.fib_multipath_hash_policy=1
```

```
net.ipv4.fib_multipath_hash_policy = 1
```

### 16. on leaf1 (shell, exit 0)

```
sonic-clear counters
```

```
Cleared counters
```

### 17. on gpu1 (shell, exit 0)

```
iperf3 -c 10.10.3.11 -P 16 -b 10M -t 6
```

```
Connecting to host 10.10.3.11, port 5201
[  5] local 10.10.1.11 port 40728 connected to 10.10.3.11 port 5201
[  7] local 10.10.1.11 port 40732 connected to 10.10.3.11 port 5201
[  9] local 10.10.1.11 port 40738 connected to 10.10.3.11 port 5201
[ 11] local 10.10.1.11 port 40750 connected to 10.10.3.11 port 5201
[ 13] local 10.10.1.11 port 40752 connected to 10.10.3.11 port 5201
[ 15] local 10.10.1.11 port 40756 connected to 10.10.3.11 port 5201
[ 17] local 10.10.1.11 port 40772 connected to 10.10.3.11 port 5201
[ 19] local 10.10.1.11 port 40774 connected to 10.10.3.11 port 5201
[ 21] local 10.10.1.11 port 40782 connected to 10.10.3.11 port 5201
[ 23] local 10.10.1.11 port 40794 connected to 10.10.3.11 port 5201
[ 25] local 10.10.1.11 port 40796 connected to 10.10.3.11 port 5201
[ 27] local 10.10.1.11 port 40810 connected to 10.10.3.11 port 5201
[ 29] local 10.10.1.11 port 40824 connected to 10.10.3.11 port 5201
[ 31] local 10.10.1.11 port 40832 connected to 10.10.3.11 port 5201
[ 33] local 10.10.1.11 port 40848 connected to 10.10.3.11 port 5201
[ 35] local 10.10.1.11 port 40860 connected to 10.10.3.11 port 5201
[ ID] Interval           Transfer     Bitrate         Retr  Cwnd
[  5]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    175 KBytes       
[  7]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    288 KBytes       
[  9]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 11]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    140 KBytes       
[ 13]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    149 KBytes       
[ 15]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    227 KBytes       
[ 17]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    140 KBytes       
[ 19]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    140 KBytes       
[ 21]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    8   87.4 KBytes       
[ 23]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   34   61.2 KBytes       
[ 25]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   40   69.9 KBytes       
[ 27]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   37   35.0 KBytes       
[ 29]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   33   35.0 KBytes       
[ 31]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   42   43.7 KBytes       
[ 33]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   44   43.7 KBytes       
[ 35]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   35   61.2 KBytes       
[SUM]   0.00-1.00   sec  20.0 MBytes   168 Mbits/sec  279             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    175 KBytes       
[  7]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    288 KBytes       
[  9]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 11]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 13]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    149 KBytes       
[ 15]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    227 KBytes       
[ 17]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 19]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 21]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    5   69.9 KBytes       
[ 23]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   18   69.9 KBytes       
[ 25]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   20   43.7 KBytes       
[ 27]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   20   43.7 KBytes       
[ 29]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   21   26.2 KBytes       
[ 31]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   16   43.7 KBytes       
[ 33]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   17   43.7 KBytes       
[ 35]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   18   26.2 KBytes       
[SUM]   1.00-2.00   sec  20.0 MBytes   168 Mbits/sec  135             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    175 KBytes       
[  7]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    288 KBytes       
[  9]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[ 11]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    140 KBytes       
[ 13]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    149 KBytes       
[ 15]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    227 KBytes       
[ 17]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    140 KBytes       
[ 19]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    140 KBytes       
[ 21]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    2   87.4 KBytes       
[ 23]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    7   52.4 KBytes       
[ 25]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   14   43.7 KBytes       
[ 27]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   12   35.0 KBytes       
[ 29]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   13   26.2 KBytes       
[ 31]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   16   43.7 KBytes       
[ 33]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   11   26.2 KBytes       
[ 35]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   15   26.2 KBytes       
[SUM]   2.00-3.00   sec  18.0 MBytes   151 Mbits/sec   90             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    175 KBytes       
[  7]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    288 KBytes       
[  9]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 11]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 13]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    149 KBytes       
[ 15]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    227 KBytes       
[ 17]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 19]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    2    105 KBytes       
[ 21]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   14   87.4 KBytes       
[ 23]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   10   43.7 KBytes       
[ 25]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   17   52.4 KBytes       
[ 27]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   22   35.0 KBytes       
[ 29]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   15   26.2 KBytes       
[ 31]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   23   43.7 KBytes       
[ 33]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   17   43.7 KBytes       
[ 35]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   15   26.2 KBytes       
[SUM]   3.00-4.00   sec  20.0 MBytes   168 Mbits/sec  135             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    175 KBytes       
[  7]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    288 KBytes       
[  9]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[ 11]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    140 KBytes       
[ 13]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    149 KBytes       
[ 15]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    227 KBytes       
[ 17]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    140 KBytes       
[ 19]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    140 KBytes       
[ 21]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    1    105 KBytes       
[ 23]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    7   61.2 KBytes       
[ 25]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   11   35.0 KBytes       
[ 27]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   12   35.0 KBytes       
[ 29]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   15   35.0 KBytes       
[ 31]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   15   35.0 KBytes       
[ 33]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   14   35.0 KBytes       
[ 35]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   12   35.0 KBytes       
[SUM]   4.00-5.00   sec  18.0 MBytes   151 Mbits/sec   87             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    175 KBytes       
[  7]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    288 KBytes       
[  9]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 11]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 13]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    149 KBytes       
[ 15]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    227 KBytes       
[ 17]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 19]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    2    131 KBytes       
[ 21]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   21   87.4 KBytes       
[ 23]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   14   52.4 KBytes       
[ 25]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   17   35.0 KBytes       
[ 27]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   20   26.2 KBytes       
[ 29]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   20   26.2 KBytes       
[ 31]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   20   26.2 KBytes       
[ 33]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   22   35.0 KBytes       
[ 35]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   18   26.2 KBytes       
[SUM]   5.00-6.00   sec  20.0 MBytes   168 Mbits/sec  154             
- - - - - - - - - - - - - - - - - - - - - - - - -
[ ID] Interval           Transfer     Bitrate         Retr
[  5]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    1             sender
[  5]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[  7]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    1             sender
[  7]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[  9]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    0             sender
[  9]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 11]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    1             sender
[ 11]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 13]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    1             sender
[ 13]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 15]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    0             sender
[ 15]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 17]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    1             sender
[ 17]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 19]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    5             sender
[ 19]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 21]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   51             sender
[ 21]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 23]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   90             sender
[ 23]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 25]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  119             sender
[ 25]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 27]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  123             sender
[ 27]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 29]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  117             sender
[ 29]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 31]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  132             sender
[ 31]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 33]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  125             sender
[ 33]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 35]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  113             sender
[ 35]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[SUM]   0.00-6.00   sec   116 MBytes   162 Mbits/sec  880             sender
[SUM]   0.00-6.02   sec   116 MBytes   162 Mbits/sec                  receiver

iperf Done.
```

### 18. on leaf1 (shell, exit 0)

```
show interfaces counters
```

```
Last cached time was 2026-12-20T02:59:21.602299
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U        2       N/A        N/A         0         0         0    6,142       N/A        N/A         0         0         0
  Ethernet4        U    6,632       N/A        N/A         0         0         0    7,910       N/A        N/A         0         0         0
  Ethernet8        U   14,050       N/A        N/A         0         0         0    6,632       N/A        N/A         0         0         0
 Ethernet12        U        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet16        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet20        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet24        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet28        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet32        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet36        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet40        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet44        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet48        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet52        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet56        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet60        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet64        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet68        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet72        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet76        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet80        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet84        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet88        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet92        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet96        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet100        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet104        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet108        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet112        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet116        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet120        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet124        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
```

### 19. on leaf1 (shell, exit 0)

```
sonic-clear counters
```

```
Cleared counters
```

### 20. on gpu1 (shell, exit 0)

```
iperf3 -c 10.10.3.11 -b 100M -t 6
```

```
Connecting to host 10.10.3.11, port 5201
[  5] local 10.10.1.11 port 60466 connected to 10.10.3.11 port 5201
[ ID] Interval           Transfer     Bitrate         Retr  Cwnd
[  5]   0.00-1.00   sec  12.0 MBytes   101 Mbits/sec    0    271 KBytes       
[  5]   1.00-2.00   sec  11.9 MBytes  99.6 Mbits/sec    0    271 KBytes       
[  5]   2.00-3.00   sec  12.0 MBytes   101 Mbits/sec    0    271 KBytes       
[  5]   3.00-4.00   sec  11.9 MBytes  99.6 Mbits/sec    0    271 KBytes       
[  5]   4.00-5.00   sec  11.9 MBytes  99.6 Mbits/sec    0    271 KBytes       
[  5]   5.00-6.00   sec  12.0 MBytes   101 Mbits/sec    0    271 KBytes       
- - - - - - - - - - - - - - - - - - - - - - - - -
[ ID] Interval           Transfer     Bitrate         Retr
[  5]   0.00-6.00   sec  71.6 MBytes   100 Mbits/sec    0             sender
[  5]   0.00-6.04   sec  71.6 MBytes  99.5 Mbits/sec                  receiver

iperf Done.
```

### 21. on leaf1 (shell, exit 0)

```
show interfaces counters
```

```
Last cached time was 2026-12-20T02:59:34.848998
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U        3       N/A        N/A         0         0         0       20       N/A        N/A         0         0         0
  Ethernet4        U    3,869       N/A        N/A         0         0         0    8,604       N/A        N/A         0         0         0
  Ethernet8        U    8,618       N/A        N/A         0         0         0    3,867       N/A        N/A         0         0         0
 Ethernet12        U        0       N/A        N/A         0         0         0        1       N/A        N/A         0         0         0
 Ethernet16        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet20        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet24        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet28        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet32        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet36        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet40        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet44        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet48        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet52        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet56        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet60        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet64        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet68        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet72        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet76        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet80        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet84        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet88        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet92        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet96        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet100        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet104        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet108        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet112        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet116        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet120        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet124        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
```

### 22. on leaf1 (shell, exit 0)

```
sonic-clear counters
```

```
Cleared counters
```

### 23. on gpu1 (shell, exit 0)

```
for p in $(seq 40000 40015); do iperf3 -c 10.10.3.11 -u -b 5M -t 2 --cport $p >/dev/null 2>&1; done; echo done
```

```
done
```

### 24. on leaf1 (shell, exit 0)

```
show interfaces counters
```

```
Last cached time was 2026-12-20T02:59:48.088655
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U        2       N/A        N/A         0         0         0      788       N/A        N/A         0         0         0
  Ethernet4        U      234       N/A        N/A         0         0         0    1,745       N/A        N/A         0         0         0
  Ethernet8        U    2,530       N/A        N/A         0         0         0      234       N/A        N/A         0         0         0
 Ethernet12        U        1       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet16        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet20        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet24        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet28        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet32        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet36        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet40        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet44        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet48        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet52        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet56        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet60        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet64        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet68        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet72        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet76        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet80        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet84        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet88        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet92        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet96        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet100        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet104        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet108        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet112        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet116        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet120        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet124        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
```

## Promises

- PASS: FRR route has two next hops
- PASS: kernel route has two nexthop lines
- PASS: maximum-paths 1 leaves one next hop
- PASS: maximum-paths 8 gives two again
- PASS: one flow, L3 hash: one uplink carries it (Ethernet0 1, Ethernet4 8621)
- PASS: 16 flows, L3 hash: all on one uplink (Ethernet0 0, Ethernet4 14368)
- PASS: hash policy starts at 0
- PASS: hash policy set to 1
- PASS: 16 flows, L4 hash: both uplinks carry traffic (Ethernet0 6142, Ethernet4 7910)
- PASS: one flow, L4 hash: still one uplink (Ethernet0 20, Ethernet4 8604)
- PASS: 16 source ports sent
- PASS: source-port entropy: both uplinks carry traffic (Ethernet0 788, Ethernet4 1745)

## Fabric check after the lab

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

Lab 04 behaved as written.
