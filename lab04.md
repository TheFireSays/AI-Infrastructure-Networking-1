# Lab 04 test

Every tagged command from the README, in order.

### 1. on leaf1 (shell, exit 0)

```
vtysh -c 'show ip route 10.10.3.0/24'
```

```
Routing entry for 10.10.3.0/24
  Known via "bgp", distance 20, metric 0, best
  Last update 00:00:11 ago
  * 10.0.1.0, via Ethernet0, weight 1
  * 10.0.2.0, via Ethernet4, weight 1
```

### 2. on leaf1 (shell, exit 0)

```
ip route show 10.10.3.0/24
```

```
10.10.3.0/24 nhid 40 proto bgp metric 20 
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
[  5] local 10.10.1.11 port 33654 connected to 10.10.3.11 port 5201
[ ID] Interval           Transfer     Bitrate         Retr  Cwnd
[  5]   0.00-1.00   sec  12.0 MBytes   101 Mbits/sec    0    262 KBytes       
[  5]   1.00-2.00   sec  11.9 MBytes  99.6 Mbits/sec    0    262 KBytes       
[  5]   2.00-3.00   sec  12.0 MBytes   101 Mbits/sec    0    262 KBytes       
[  5]   3.00-4.00   sec  11.9 MBytes  99.6 Mbits/sec    0    262 KBytes       
[  5]   4.00-5.00   sec  11.9 MBytes  99.6 Mbits/sec    0    262 KBytes       
[  5]   5.00-6.00   sec  12.0 MBytes   101 Mbits/sec    0    262 KBytes       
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
Last cached time was 2026-12-17T02:21:32.329199
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U        1       N/A        N/A         0         0         0        1       N/A        N/A         0         0         0
  Ethernet4        U    3,347       N/A        N/A         0         0         0    8,620       N/A        N/A         0         0         0
  Ethernet8        U    8,619       N/A        N/A         0         0         0    3,347       N/A        N/A         0         0         0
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
[  5] local 10.10.1.11 port 51862 connected to 10.10.3.11 port 5201
[  7] local 10.10.1.11 port 51868 connected to 10.10.3.11 port 5201
[  9] local 10.10.1.11 port 51880 connected to 10.10.3.11 port 5201
[ 11] local 10.10.1.11 port 51896 connected to 10.10.3.11 port 5201
[ 13] local 10.10.1.11 port 51902 connected to 10.10.3.11 port 5201
[ 15] local 10.10.1.11 port 51912 connected to 10.10.3.11 port 5201
[ 17] local 10.10.1.11 port 51922 connected to 10.10.3.11 port 5201
[ 19] local 10.10.1.11 port 51928 connected to 10.10.3.11 port 5201
[ 21] local 10.10.1.11 port 51932 connected to 10.10.3.11 port 5201
[ 23] local 10.10.1.11 port 51938 connected to 10.10.3.11 port 5201
[ 25] local 10.10.1.11 port 51944 connected to 10.10.3.11 port 5201
[ 27] local 10.10.1.11 port 51946 connected to 10.10.3.11 port 5201
[ 29] local 10.10.1.11 port 51958 connected to 10.10.3.11 port 5201
[ 31] local 10.10.1.11 port 51962 connected to 10.10.3.11 port 5201
[ 33] local 10.10.1.11 port 51972 connected to 10.10.3.11 port 5201
[ 35] local 10.10.1.11 port 51988 connected to 10.10.3.11 port 5201
[ ID] Interval           Transfer     Bitrate         Retr  Cwnd
[  5]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  7]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  9]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 11]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[ 13]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 15]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    288 KBytes       
[ 17]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    288 KBytes       
[ 19]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    2    192 KBytes       
[ 21]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   15   87.4 KBytes       
[ 23]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   29   69.9 KBytes       
[ 25]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   27   61.2 KBytes       
[ 27]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   42   61.2 KBytes       
[ 29]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   42   43.7 KBytes       
[ 31]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   49   43.7 KBytes       
[ 33]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   39   52.4 KBytes       
[ 35]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   42   35.0 KBytes       
[SUM]   0.00-1.00   sec  20.0 MBytes   168 Mbits/sec  287             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  7]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  9]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 11]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[ 13]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 15]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    288 KBytes       
[ 17]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    288 KBytes       
[ 19]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    2   96.1 KBytes       
[ 21]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   13   87.4 KBytes       
[ 23]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    5   96.1 KBytes       
[ 25]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   10   69.9 KBytes       
[ 27]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   13   61.2 KBytes       
[ 29]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   12   43.7 KBytes       
[ 31]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   15   35.0 KBytes       
[ 33]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   14   17.5 KBytes       
[ 35]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   21   35.0 KBytes       
[SUM]   1.00-2.00   sec  20.0 MBytes   168 Mbits/sec  105             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[  7]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[  9]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[ 11]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    157 KBytes       
[ 13]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[ 15]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    9    201 KBytes       
[ 17]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   26    140 KBytes       
[ 19]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   21   61.2 KBytes       
[ 21]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   16   69.9 KBytes       
[ 23]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   22   69.9 KBytes       
[ 25]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   17   69.9 KBytes       
[ 27]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   13   52.4 KBytes       
[ 29]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   12   61.2 KBytes       
[ 31]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    8   61.2 KBytes       
[ 33]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   13   43.7 KBytes       
[ 35]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   14   43.7 KBytes       
[SUM]   2.00-3.00   sec  18.0 MBytes   151 Mbits/sec  171             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  7]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  9]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 11]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[ 13]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 15]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    9    140 KBytes       
[ 17]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    8    105 KBytes       
[ 19]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   11   69.9 KBytes       
[ 21]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   11   87.4 KBytes       
[ 23]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   16   78.6 KBytes       
[ 25]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   18   78.6 KBytes       
[ 27]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   21   61.2 KBytes       
[ 29]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   21   35.0 KBytes       
[ 31]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   27   26.2 KBytes       
[ 33]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   30   35.0 KBytes       
[ 35]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   24   17.5 KBytes       
[SUM]   3.00-4.00   sec  20.0 MBytes   168 Mbits/sec  196             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[  7]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[  9]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[ 11]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    157 KBytes       
[ 13]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[ 15]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    140 KBytes       
[ 17]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    140 KBytes       
[ 19]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    1   96.1 KBytes       
[ 21]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    6   87.4 KBytes       
[ 23]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   10   69.9 KBytes       
[ 25]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   16   43.7 KBytes       
[ 27]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   23   43.7 KBytes       
[ 29]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   18   43.7 KBytes       
[ 31]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   19   43.7 KBytes       
[ 33]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   21   43.7 KBytes       
[ 35]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   22   52.4 KBytes       
[SUM]   4.00-5.00   sec  18.0 MBytes   151 Mbits/sec  136             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  7]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  9]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 11]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[ 13]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 15]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    1    140 KBytes       
[ 17]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    1    140 KBytes       
[ 19]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   10   61.2 KBytes       
[ 21]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   12   61.2 KBytes       
[ 23]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   13   69.9 KBytes       
[ 25]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   14   52.4 KBytes       
[ 27]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   16   43.7 KBytes       
[ 29]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   18   43.7 KBytes       
[ 31]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   19   52.4 KBytes       
[ 33]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   17   52.4 KBytes       
[ 35]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   18   43.7 KBytes       
[SUM]   5.00-6.00   sec  20.0 MBytes   168 Mbits/sec  139             
- - - - - - - - - - - - - - - - - - - - - - - - -
[ ID] Interval           Transfer     Bitrate         Retr
[  5]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    0             sender
[  5]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[  7]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    0             sender
[  7]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[  9]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    0             sender
[  9]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 11]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    0             sender
[ 11]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 13]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    0             sender
[ 13]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 15]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   19             sender
[ 15]   0.00-6.02   sec  7.18 MBytes  9.99 Mbits/sec                  receiver
[ 17]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   35             sender
[ 17]   0.00-6.02   sec  7.12 MBytes  9.92 Mbits/sec                  receiver
[ 19]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   47             sender
[ 19]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 21]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   73             sender
[ 21]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 23]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   95             sender
[ 23]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 25]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  102             sender
[ 25]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 27]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  128             sender
[ 27]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 29]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  123             sender
[ 29]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 31]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  137             sender
[ 31]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 33]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  134             sender
[ 33]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 35]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  141             sender
[ 35]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[SUM]   0.00-6.00   sec   116 MBytes   162 Mbits/sec  1034             sender
[SUM]   0.00-6.02   sec   116 MBytes   161 Mbits/sec                  receiver

iperf Done.
```

### 13. on leaf1 (shell, exit 0)

```
show interfaces counters
```

```
Last cached time was 2026-12-17T02:21:45.527236
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U        1       N/A        N/A         0         0         0        1       N/A        N/A         0         0         0
  Ethernet4        U    6,226       N/A        N/A         0         0         0   14,663       N/A        N/A         0         0         0
  Ethernet8        U   14,661       N/A        N/A         0         0         0    6,224       N/A        N/A         0         0         0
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
[  5] local 10.10.1.11 port 51508 connected to 10.10.3.11 port 5201
[  7] local 10.10.1.11 port 51524 connected to 10.10.3.11 port 5201
[  9] local 10.10.1.11 port 51530 connected to 10.10.3.11 port 5201
[ 11] local 10.10.1.11 port 51540 connected to 10.10.3.11 port 5201
[ 13] local 10.10.1.11 port 51542 connected to 10.10.3.11 port 5201
[ 15] local 10.10.1.11 port 51556 connected to 10.10.3.11 port 5201
[ 17] local 10.10.1.11 port 51560 connected to 10.10.3.11 port 5201
[ 19] local 10.10.1.11 port 51574 connected to 10.10.3.11 port 5201
[ 21] local 10.10.1.11 port 51584 connected to 10.10.3.11 port 5201
[ 23] local 10.10.1.11 port 51596 connected to 10.10.3.11 port 5201
[ 25] local 10.10.1.11 port 51610 connected to 10.10.3.11 port 5201
[ 27] local 10.10.1.11 port 51622 connected to 10.10.3.11 port 5201
[ 29] local 10.10.1.11 port 51636 connected to 10.10.3.11 port 5201
[ 31] local 10.10.1.11 port 51648 connected to 10.10.3.11 port 5201
[ 33] local 10.10.1.11 port 51650 connected to 10.10.3.11 port 5201
[ 35] local 10.10.1.11 port 51652 connected to 10.10.3.11 port 5201
[ ID] Interval           Transfer     Bitrate         Retr  Cwnd
[  5]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    262 KBytes       
[  7]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    262 KBytes       
[  9]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 11]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 13]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[ 15]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 17]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    271 KBytes       
[ 19]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec    1    280 KBytes       
[ 21]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   14    157 KBytes       
[ 23]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   43   61.2 KBytes       
[ 25]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   41   43.7 KBytes       
[ 27]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   47   61.2 KBytes       
[ 29]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   31   43.7 KBytes       
[ 31]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   45   43.7 KBytes       
[ 33]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   39   35.0 KBytes       
[ 35]   0.00-1.00   sec  1.25 MBytes  10.5 Mbits/sec   40   35.0 KBytes       
[SUM]   0.00-1.00   sec  20.0 MBytes   168 Mbits/sec  304             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  7]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  9]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 11]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 13]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[ 15]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 17]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    271 KBytes       
[ 19]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    280 KBytes       
[ 21]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[ 23]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    2   87.4 KBytes       
[ 25]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    8   43.7 KBytes       
[ 27]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   10   61.2 KBytes       
[ 29]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   10   52.4 KBytes       
[ 31]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec    5   61.2 KBytes       
[ 33]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   15   43.7 KBytes       
[ 35]   1.00-2.00   sec  1.25 MBytes  10.5 Mbits/sec   19   61.2 KBytes       
[SUM]   1.00-2.00   sec  20.0 MBytes   168 Mbits/sec   69             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[  7]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[  9]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    140 KBytes       
[ 11]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[ 13]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    157 KBytes       
[ 15]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    140 KBytes       
[ 17]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    271 KBytes       
[ 19]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    0    280 KBytes       
[ 21]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    8    114 KBytes       
[ 23]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    6    105 KBytes       
[ 25]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    6   69.9 KBytes       
[ 27]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   11   87.4 KBytes       
[ 29]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   11   52.4 KBytes       
[ 31]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec    6   69.9 KBytes       
[ 33]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   10   52.4 KBytes       
[ 35]   2.00-3.00   sec  1.12 MBytes  9.44 Mbits/sec   10   61.2 KBytes       
[SUM]   2.00-3.00   sec  18.0 MBytes   151 Mbits/sec   68             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  7]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  9]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 11]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 13]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[ 15]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 17]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    0    271 KBytes       
[ 19]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec    3    192 KBytes       
[ 21]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   14    122 KBytes       
[ 23]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   11    122 KBytes       
[ 25]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   17   69.9 KBytes       
[ 27]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   15   61.2 KBytes       
[ 29]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   12   61.2 KBytes       
[ 31]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   14   43.7 KBytes       
[ 33]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   17   43.7 KBytes       
[ 35]   3.00-4.00   sec  1.25 MBytes  10.5 Mbits/sec   17   61.2 KBytes       
[SUM]   3.00-4.00   sec  20.0 MBytes   168 Mbits/sec  120             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[  7]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[  9]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    140 KBytes       
[ 11]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    262 KBytes       
[ 13]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    157 KBytes       
[ 15]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    140 KBytes       
[ 17]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    271 KBytes       
[ 19]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    192 KBytes       
[ 21]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    0    140 KBytes       
[ 23]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    5   78.6 KBytes       
[ 25]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    7   52.4 KBytes       
[ 27]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   10   52.4 KBytes       
[ 29]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    9   61.2 KBytes       
[ 31]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec    8   69.9 KBytes       
[ 33]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   11   69.9 KBytes       
[ 35]   4.00-5.00   sec  1.12 MBytes  9.44 Mbits/sec   11   61.2 KBytes       
[SUM]   4.00-5.00   sec  18.0 MBytes   151 Mbits/sec   61             
- - - - - - - - - - - - - - - - - - - - - - - - -
[  5]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  7]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[  9]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 11]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    262 KBytes       
[ 13]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    157 KBytes       
[ 15]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    140 KBytes       
[ 17]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    0    271 KBytes       
[ 19]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec    6    140 KBytes       
[ 21]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   17   78.6 KBytes       
[ 23]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   15   69.9 KBytes       
[ 25]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   10   43.7 KBytes       
[ 27]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   13   43.7 KBytes       
[ 29]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   12   52.4 KBytes       
[ 31]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   13   43.7 KBytes       
[ 33]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   11   52.4 KBytes       
[ 35]   5.00-6.00   sec  1.25 MBytes  10.5 Mbits/sec   13   43.7 KBytes       
[SUM]   5.00-6.00   sec  20.0 MBytes   168 Mbits/sec  110             
- - - - - - - - - - - - - - - - - - - - - - - - -
[ ID] Interval           Transfer     Bitrate         Retr
[  5]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    1             sender
[  5]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[  7]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    1             sender
[  7]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[  9]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    0             sender
[  9]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 11]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    0             sender
[ 11]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 13]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    0             sender
[ 13]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 15]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    0             sender
[ 15]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 17]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec    1             sender
[ 17]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 19]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   10             sender
[ 19]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 21]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   53             sender
[ 21]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 23]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   82             sender
[ 23]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 25]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   89             sender
[ 25]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 27]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  106             sender
[ 27]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 29]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   85             sender
[ 29]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 31]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec   91             sender
[ 31]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 33]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  103             sender
[ 33]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[ 35]   0.00-6.00   sec  7.25 MBytes  10.1 Mbits/sec  110             sender
[ 35]   0.00-6.02   sec  7.25 MBytes  10.1 Mbits/sec                  receiver
[SUM]   0.00-6.00   sec   116 MBytes   162 Mbits/sec  732             sender
[SUM]   0.00-6.02   sec   116 MBytes   162 Mbits/sec                  receiver

iperf Done.
```

### 18. on leaf1 (shell, exit 0)

```
show interfaces counters
```

```
Last cached time was 2026-12-17T02:21:58.681559
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U        0       N/A        N/A         0         0         0    7,914       N/A        N/A         0         0         0
  Ethernet4        U    6,014       N/A        N/A         0         0         0    6,156       N/A        N/A         0         0         0
  Ethernet8        U   14,070       N/A        N/A         0         0         0    6,014       N/A        N/A         0         0         0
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
[  5] local 10.10.1.11 port 34212 connected to 10.10.3.11 port 5201
[ ID] Interval           Transfer     Bitrate         Retr  Cwnd
[  5]   0.00-1.00   sec  12.0 MBytes   101 Mbits/sec    0    262 KBytes       
[  5]   1.00-2.00   sec  11.9 MBytes  99.6 Mbits/sec    0    262 KBytes       
[  5]   2.00-3.00   sec  12.0 MBytes   101 Mbits/sec    0    262 KBytes       
[  5]   3.00-4.00   sec  11.9 MBytes  99.6 Mbits/sec    0    262 KBytes       
[  5]   4.00-5.00   sec  11.9 MBytes  99.6 Mbits/sec    0    262 KBytes       
[  5]   5.00-6.00   sec  12.0 MBytes   101 Mbits/sec    0    262 KBytes       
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
Last cached time was 2026-12-17T02:22:11.757477
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U        0       N/A        N/A         0         0         0    8,602       N/A        N/A         0         0         0
  Ethernet4        U    3,543       N/A        N/A         0         0         0       17       N/A        N/A         0         0         0
  Ethernet8        U    8,619       N/A        N/A         0         0         0    3,543       N/A        N/A         0         0         0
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
Last cached time was 2026-12-17T02:22:24.832917
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U        4       N/A        N/A         0         0         0    1,111       N/A        N/A         0         0         0
  Ethernet4        U      230       N/A        N/A         0         0         0    1,427       N/A        N/A         0         0         0
  Ethernet8        U    2,530       N/A        N/A         0         0         0      228       N/A        N/A         0         0         0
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

## Promises

- PASS: FRR route has two next hops
- PASS: kernel route has two nexthop lines
- PASS: maximum-paths 1 leaves one next hop
- PASS: maximum-paths 8 gives two again
- PASS: one flow, L3 hash: one uplink carries it (Ethernet0 1, Ethernet4 8620)
- PASS: 16 flows, L3 hash: all on one uplink (Ethernet0 1, Ethernet4 14663)
- PASS: hash policy starts at 0
- PASS: hash policy set to 1
- PASS: 16 flows, L4 hash: both uplinks carry traffic (Ethernet0 7914, Ethernet4 6156)
- PASS: one flow, L4 hash: still one uplink (Ethernet0 8602, Ethernet4 17)
- PASS: 16 source ports sent
- PASS: source-port entropy: both uplinks carry traffic (Ethernet0 1111, Ethernet4 1427)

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
