# Lab 09 test

### 1. on codespace (shell, exit 0)

```
make links SPEED=200M
```

```
LINK           END-A        END-B        SPEED    LOSS   QUEUE 
spine1-leaf1   spine1:eth1  leaf1:eth1   200Mbit  -      10000 
spine1-leaf2   spine1:eth2  leaf2:eth1   200Mbit  -      10000 
spine2-leaf1   spine2:eth1  leaf1:eth2   200Mbit  -      10000 
spine2-leaf2   spine2:eth2  leaf2:eth2   200Mbit  -      10000 
leaf1-gpu1     leaf1:eth3   gpu1:eth1    200Mbit  -      10000 
leaf1-gpu2     leaf1:eth4   gpu2:eth1    200Mbit  -      10000 
leaf2-gpu3     leaf2:eth3   gpu3:eth1    200Mbit  -      10000 
leaf2-gpu4     leaf2:eth4   gpu4:eth1    200Mbit  -      10000 
```

### 2. on codespace (shell, exit 0)

```
make allreduce SIZE=200M
```

```
Ring all-reduce of 200M over gpu1 gpu2 gpu3 gpu4 (back to gpu1)
Each round, every host sends one 50.0 MB chunk to the next host.

ROUND   PHASE              SECONDS  RETRANS   SLOWEST HOP
1       reduce-scatter        3.14        1   gpu4 to gpu1 (2.50 s)
2       reduce-scatter        2.51        0   gpu4 to gpu1 (2.04 s)
3       reduce-scatter        3.13        0   gpu1 to gpu2 (2.59 s)
4       all-gather            2.81        0   gpu4 to gpu1 (2.33 s)
5       all-gather            3.40        0   gpu4 to gpu1 (2.71 s)
6       all-gather            3.16        0   gpu1 to gpu2 (2.66 s)

Total time: 18.74 s
algbw = SIZE / time       = 10.7 MB/s (85 Mbit/s)
busbw = algbw x 2(N-1)/N  = 16.0 MB/s (128 Mbit/s)
Compare busbw with the speed of the slowest link in the ring.
TCP resent 1 packets in all (RETRANS). A healthy fabric shows tens; a lossy link shows thousands. The switch DROPS counters show where packets were really dropped.
```

### 3. on codespace (shell, exit 0)

```
make break TICKET=3
```

```
TICKET 3: All-reduce is much slower than yesterday and nothing is down

The nightly all-reduce test is much slower than last week.
Every link is up, every BGP session is up, make pingmesh is all ok.

Find the cause, fix it on the switches, then run: make grade
```

### 4. on codespace (shell, exit 0)

```
make allreduce SIZE=200M
```

```
Ring all-reduce of 200M over gpu1 gpu2 gpu3 gpu4 (back to gpu1)
Each round, every host sends one 50.0 MB chunk to the next host.

ROUND   PHASE              SECONDS  RETRANS   SLOWEST HOP
1       reduce-scatter        6.64      177   gpu2 to gpu3 (6.25 s)
2       reduce-scatter        7.54      201   gpu2 to gpu3 (6.96 s)
3       reduce-scatter        6.62      172   gpu2 to gpu3 (6.10 s)
4       all-gather            5.99      152   gpu2 to gpu3 (4.29 s)
5       all-gather            7.48      158   gpu2 to gpu3 (6.26 s)
6       all-gather            7.16      170   gpu2 to gpu3 (5.39 s)

Total time: 42.02 s
algbw = SIZE / time       = 4.8 MB/s (38 Mbit/s)
busbw = algbw x 2(N-1)/N  = 7.1 MB/s (57 Mbit/s)
Compare busbw with the speed of the slowest link in the ring.
TCP resent 1030 packets in all (RETRANS). A healthy fabric shows tens; a lossy link shows thousands. The switch DROPS counters show where packets were really dropped.
```

### 5. on codespace (shell, exit 0)

```
make check
```

```
bash scripts/fabric-check.sh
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

### 6. on codespace (shell, exit 0)

```
make pingmesh
```

```
from\to   gpu1   gpu2   gpu3   gpu4   
gpu1      -      ok     ok     ok     
gpu2      ok     -      ok     ok     
gpu3      ok     ok     -      ok     
gpu4      ok     ok     ok     -      
```

### 7. on codespace (shell, exit 0)

```
make pingmesh COUNT=300
```

```
from\to   gpu1   gpu2   gpu3   gpu4   
gpu1      -      0.0%   7.7%   0.0%   
gpu2      0.0%   -      3.7%   0.0%   
gpu3      6.3%   6.3%   -      0.0%   
gpu4      0.0%   0.0%   0.0%   -      
Percent of 300 pings lost, from each row's host to each column's.
```

### 8. on codespace (shell, exit 0)

```
docker exec clab-fabric-gpu1 traceroute -n -q 1 10.10.3.11
```

```
traceroute to 10.10.3.11 (10.10.3.11), 30 hops max, 46 byte packets
 1  10.10.1.1  0.110 ms
 2  10.0.2.0  0.192 ms
 3  10.0.2.3  0.242 ms
 4  10.10.3.11  0.270 ms
```

### 9. on codespace (shell, exit 0)

```
docker exec clab-fabric-gpu1 traceroute -n -q 1 10.10.4.11
```

```
traceroute to 10.10.4.11 (10.10.4.11), 30 hops max, 46 byte packets
 1  10.10.1.1  0.105 ms
 2  10.0.1.0  0.741 ms
 3  10.0.1.3  0.776 ms
 4  10.10.4.11  0.327 ms
```

### 10. on codespace (shell, exit 0)

```
docker exec clab-fabric-gpu3 traceroute -n -q 1 10.10.1.11
```

```
traceroute to 10.10.1.11 (10.10.1.11), 30 hops max, 46 byte packets
 1  10.10.3.1  0.131 ms
 2  10.0.2.2  0.132 ms
 3  10.0.2.1  0.241 ms
 4  10.10.1.11  0.325 ms
```

### 11. on codespace (shell, exit 0)

```
make counters
```

```
SWITCH  PORT        PEER          RX_PKTS      TX_PKTS    DROPS
spine1  Ethernet0   leaf1           42125        69359        0
spine1  Ethernet4   leaf2           69356        42139        0
spine2  Ethernet0   leaf1           68424        41356      657
spine2  Ethernet4   leaf2           41351        68440        0
leaf1   Ethernet0   spine1          69349        42135        0
leaf1   Ethernet4   spine2          40690        69495     1061
leaf1   Ethernet8   gpu1           110752       110440        0
leaf1   Ethernet12  gpu2           110598       109340        0
leaf2   Ethernet0   spine1          42129        69364        0
leaf2   Ethernet4   spine2          68430        41359        0
leaf2   Ethernet8   gpu3           110025       109201        0
leaf2   Ethernet12  gpu4           110119       110802        0
```

### Drain: spine2-leaf1 is lossy; shutting BGP to 10.0.2.0 and leaf1 Ethernet4

### 12. on codespace (shell, exit 0)

```
make allreduce SIZE=200M
```

```
Ring all-reduce of 200M over gpu1 gpu2 gpu3 gpu4 (back to gpu1)
Each round, every host sends one 50.0 MB chunk to the next host.

ROUND   PHASE              SECONDS  RETRANS   SLOWEST HOP
1       reduce-scatter        3.06        0   gpu4 to gpu1 (2.38 s)
2       reduce-scatter        3.06        0   gpu2 to gpu3 (2.45 s)
3       reduce-scatter        3.07        0   gpu4 to gpu1 (2.45 s)
4       all-gather            2.48        1   gpu3 to gpu4 (2.10 s)
5       all-gather            2.76        1   gpu2 to gpu3 (2.30 s)
6       all-gather            3.34        1   gpu4 to gpu1 (2.66 s)

Total time: 18.33 s
algbw = SIZE / time       = 10.9 MB/s (87 Mbit/s)
busbw = algbw x 2(N-1)/N  = 16.4 MB/s (131 Mbit/s)
Compare busbw with the speed of the slowest link in the ring.
TCP resent 3 packets in all (RETRANS). A healthy fabric shows tens; a lossy link shows thousands. The switch DROPS counters show where packets were really dropped.
```

### Repair: clear the loss, start the port

```
LINK           END-A        END-B        SPEED    LOSS   QUEUE 
spine1-leaf1   spine1:eth1  leaf1:eth1   200Mbit  -      10000 
spine1-leaf2   spine1:eth2  leaf2:eth1   200Mbit  -      10000 
spine2-leaf1   spine2:eth1  leaf1:eth2   200Mbit  -      10000 
spine2-leaf2   spine2:eth2  leaf2:eth2   200Mbit  -      10000 
leaf1-gpu1     leaf1:eth3   gpu1:eth1    200Mbit  -      10000 
leaf1-gpu2     leaf1:eth4   gpu2:eth1    200Mbit  -      10000 
leaf2-gpu3     leaf2:eth3   gpu3:eth1    200Mbit  -      10000 
leaf2-gpu4     leaf2:eth4   gpu4:eth1    200Mbit  -      10000 
from\to   gpu1   gpu2   gpu3   gpu4   
gpu1      -      0.0%   0.0%   0.0%   
gpu2      0.0%   -      0.0%   0.0%   
gpu3      0.0%   0.0%   -      0.0%   
gpu4      0.0%   0.0%   0.0%   -      
Percent of 300 pings lost, from each row's host to each column's.
PASS  spine1: 2 BGP sessions up
PASS  spine2: 2 BGP sessions up
PASS  leaf1: 2 BGP sessions up
PASS  leaf2: 2 BGP sessions up
PASS  every fabric port is up
PASS  jumbo frames fit on every link
PASS  no lossy links, no lost pings between the racks
PASS  leaf1 has 2 paths to the other rack
NOTE  leaf1 hashes on addresses only (policy 0). Fine for a lab, not for a job: see lab 04.
PASS  leaf2 has 2 paths to the other rack
NOTE  leaf2 hashes on addresses only (policy 0). Fine for a lab, not for a job: see lab 04.

All checks passed. Ticket closed.
```

## Promises

- PASS: a fabric link was made lossy (spine2-leaf1)
- PASS: baseline: retransmits low, tens not thousands (1)
- PASS: lossy link slows the all-reduce (18.74 s to 42.02 s)
- PASS: lossy link: retransmits climb into the thousands (1 to 1030)
- PASS: make check passes with the lossy link
- PASS: 3-ping pingmesh is all ok, or shows one or two misses
- PASS: 300-ping pingmesh shows loss on some pairs
- PASS: counters show drops on the lossy link (spine2 657, leaf1 1061)
- PASS: drained: all-reduce back near baseline (18.74 s, now 18.33 s)
- PASS: drained: retransmits back near baseline (3)
- PASS: repaired: 300-ping pingmesh clean
- PASS: repaired: make grade passes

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

Lab 09 behaved as written.
