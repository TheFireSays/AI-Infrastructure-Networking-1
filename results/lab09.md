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
1       reduce-scatter        3.02        0   gpu4 to gpu1 (2.49 s)
2       reduce-scatter        3.30        0   gpu3 to gpu4 (2.70 s)
3       reduce-scatter        3.02        1   gpu4 to gpu1 (2.41 s)
4       all-gather            3.32        0   gpu1 to gpu2 (2.72 s)
5       all-gather            3.04        0   gpu2 to gpu3 (2.45 s)
6       all-gather            2.98        0   gpu2 to gpu3 (2.35 s)

Total time: 19.23 s
algbw = SIZE / time       = 10.4 MB/s (83 Mbit/s)
busbw = algbw x 2(N-1)/N  = 15.6 MB/s (125 Mbit/s)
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
1       reduce-scatter        6.03      169   gpu2 to gpu3 (5.17 s)
2       reduce-scatter        6.02      155   gpu2 to gpu3 (5.59 s)
3       reduce-scatter        6.29      171   gpu2 to gpu3 (6.01 s)
4       all-gather            5.78      151   gpu2 to gpu3 (5.40 s)
5       all-gather            6.63      175   gpu2 to gpu3 (5.91 s)
6       all-gather            6.39      182   gpu2 to gpu3 (6.00 s)

Total time: 37.68 s
algbw = SIZE / time       = 5.3 MB/s (42 Mbit/s)
busbw = algbw x 2(N-1)/N  = 8.0 MB/s (64 Mbit/s)
Compare busbw with the speed of the slowest link in the ring.
TCP resent 1003 packets in all (RETRANS). A healthy fabric shows tens; a lossy link shows thousands. The switch DROPS counters show where packets were really dropped.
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
gpu1      -      0.0%   0.0%   0.0%   
gpu2      0.0%   -      7.3%   6.0%   
gpu3      0.0%   8.3%   -      0.0%   
gpu4      0.0%   6.3%   0.0%   -      
Percent of 300 pings lost, from each row's host to each column's.
```

### 8. on codespace (shell, exit 0)

```
docker exec clab-fabric-gpu1 traceroute -n -q 1 10.10.3.11
```

```
traceroute to 10.10.3.11 (10.10.3.11), 30 hops max, 46 byte packets
 1  10.10.1.1  0.125 ms
 2  10.0.2.0  0.080 ms
 3  10.0.2.3  0.246 ms
 4  10.10.3.11  0.294 ms
```

### 9. on codespace (shell, exit 0)

```
docker exec clab-fabric-gpu1 traceroute -n -q 1 10.10.4.11
```

```
traceroute to 10.10.4.11 (10.10.4.11), 30 hops max, 46 byte packets
 1  10.10.1.1  0.064 ms
 2  10.0.2.0  0.193 ms
 3  10.0.2.3  0.247 ms
 4  10.10.4.11  0.270 ms
```

### 10. on codespace (shell, exit 0)

```
docker exec clab-fabric-gpu3 traceroute -n -q 1 10.10.1.11
```

```
traceroute to 10.10.1.11 (10.10.1.11), 30 hops max, 46 byte packets
 1  10.10.3.1  0.073 ms
 2  10.0.2.2  0.198 ms
 3  10.0.2.1  0.254 ms
 4  10.10.1.11  0.277 ms
```

### 11. on codespace (shell, exit 0)

```
make counters
```

```
SWITCH  PORT        PEER          RX_PKTS      TX_PKTS    DROPS
spine1  Ethernet0   leaf1           68638        41336      595
spine1  Ethernet4   leaf2           41324        68650        0
spine2  Ethernet0   leaf1           42038        69328        0
spine2  Ethernet4   leaf2           69316        42052        0
leaf1   Ethernet0   spine1          40731        69696     1048
leaf1   Ethernet4   spine2          69318        42048        0
leaf1   Ethernet8   gpu1           110952       110518        0
leaf1   Ethernet12  gpu2           110877       109644        0
leaf2   Ethernet0   spine1          68640        41334        0
leaf2   Ethernet4   spine2          42042        69326        0
leaf2   Ethernet8   gpu3           110292       109540        0
leaf2   Ethernet12  gpu4           110155       110956        0
```

### Drain: spine1-leaf1 is lossy; shutting BGP to 10.0.1.0 and leaf1 Ethernet0

### 12. on codespace (shell, exit 0)

```
make allreduce SIZE=200M
```

```
Ring all-reduce of 200M over gpu1 gpu2 gpu3 gpu4 (back to gpu1)
Each round, every host sends one 50.0 MB chunk to the next host.

ROUND   PHASE              SECONDS  RETRANS   SLOWEST HOP
1       reduce-scatter        2.70        2   gpu4 to gpu1 (2.15 s)
2       reduce-scatter        3.26        0   gpu2 to gpu3 (2.65 s)
3       reduce-scatter        3.84        0   gpu3 to gpu4 (3.25 s)
4       all-gather            2.74        1   gpu3 to gpu4 (2.16 s)
5       all-gather            2.75        0   gpu4 to gpu1 (2.14 s)
6       all-gather            2.73        0   gpu3 to gpu4 (2.12 s)

Total time: 18.57 s
algbw = SIZE / time       = 10.8 MB/s (86 Mbit/s)
busbw = algbw x 2(N-1)/N  = 16.2 MB/s (129 Mbit/s)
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

- PASS: a fabric link was made lossy (spine1-leaf1)
- PASS: baseline: retransmits low, tens not thousands (1)
- PASS: lossy link slows the all-reduce (19.23 s to 37.68 s)
- PASS: lossy link: retransmits climb into the thousands (1 to 1003)
- PASS: make check passes with the lossy link
- PASS: 3-ping pingmesh is all ok, or shows one or two misses
- PASS: 300-ping pingmesh shows loss on some pairs
- PASS: counters show drops on the lossy link (spine1 595, leaf1 1048)
- PASS: drained: all-reduce back near baseline (19.23 s, now 18.57 s)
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
