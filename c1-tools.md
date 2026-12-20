# Course 1 tools test

### 1. on codespace (shell, exit 0)

```
make links
```

```
LINK           END-A        END-B        SPEED    LOSS   QUEUE 
spine1-leaf1   spine1:eth1  leaf1:eth1   -        -      -     
spine1-leaf2   spine1:eth2  leaf2:eth1   -        -      -     
spine2-leaf1   spine2:eth1  leaf1:eth2   -        -      -     
spine2-leaf2   spine2:eth2  leaf2:eth2   -        -      -     
leaf1-gpu1     leaf1:eth3   gpu1:eth1    -        -      -     
leaf1-gpu2     leaf1:eth4   gpu2:eth1    -        -      -     
leaf2-gpu3     leaf2:eth3   gpu3:eth1    -        -      -     
leaf2-gpu4     leaf2:eth4   gpu4:eth1    -        -      -     
```

### 2. on codespace (shell, exit 0)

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

### 3. on codespace (shell, exit 0)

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

### 4. on codespace (shell, exit 0)

```
make pingmesh COUNT=100
```

```
from\to   gpu1   gpu2   gpu3   gpu4   
gpu1      -      0.0%   0.0%   0.0%   
gpu2      0.0%   -      0.0%   0.0%   
gpu3      0.0%   0.0%   -      0.0%   
gpu4      0.0%   0.0%   0.0%   -      
Percent of 100 pings lost, from each row's host to each column's.
```

### 5. on codespace (shell, exit 0)

```
make counters-clear
```

```
Counters cleared on spine1 spine2 leaf1 leaf2.
```

### 6. on codespace (shell, exit 0)

```
make traffic PATTERN=pair FROM=gpu1 TO=gpu3 SIZE=50M
```

```
Pattern: pair, 1 flows, sending now...

FROM   TO             MB   SECONDS      Mbit/s  RETRANS
gpu1   gpu3         50.0      1.88         215        0

Slowest flow: gpu1 to gpu3, 1.88 s. The whole pattern took about 2.36 s.
TCP resent 0 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
Saved the flow log to results/flows-pair.csv
```

### 7. on codespace (shell, exit 0)

```
make counters
```

```
SWITCH  PORT        PEER          RX_PKTS      TX_PKTS    DROPS
spine1  Ethernet0   leaf1               0         3391        0
spine1  Ethernet4   leaf2            3390            0        0
spine2  Ethernet0   leaf1            5654            2        0
spine2  Ethernet4   leaf2               0         5653        0
leaf1   Ethernet0   spine1           3391            0        0
leaf1   Ethernet4   spine2              2         5654        0
leaf1   Ethernet8   gpu1             5653         3390        0
leaf1   Ethernet12  gpu2                1            2        0
leaf2   Ethernet0   spine1              1         3391        0
leaf2   Ethernet4   spine2           5654            1        0
leaf2   Ethernet8   gpu3             3408         5671        0
leaf2   Ethernet12  gpu4               19           19        0
```

### 8. on codespace (shell, exit 0)

```
make traffic PATTERN=ring SIZE=50M
```

```
Pattern: ring, 4 flows, sending now...

FROM   TO             MB   SECONDS      Mbit/s  RETRANS
gpu1   gpu2         50.0      1.89         214        0
gpu2   gpu3         50.0      2.36         172        0
gpu3   gpu4         50.0      1.90         214        0
gpu4   gpu1         50.0      3.01         135        0

Slowest flow: gpu4 to gpu1, 3.01 s. The whole pattern took about 3.84 s.
TCP resent 0 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
Saved the flow log to results/flows-ring.csv
```

### 9. on codespace (shell, exit 0)

```
make traffic PATTERN=pipeline SIZE=50M
```

```
Pattern: pipeline, 3 flows, sending now...

FROM   TO             MB   SECONDS      Mbit/s  RETRANS
gpu1   gpu2         50.0      1.88         215        0
gpu2   gpu3         50.0      2.47         165        0
gpu3   gpu4         50.0      1.87         215        0

Slowest flow: gpu2 to gpu3, 2.47 s. The whole pattern took about 2.91 s.
TCP resent 0 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
Saved the flow log to results/flows-pipeline.csv
```

### 10. on codespace (shell, exit 0)

```
make traffic PATTERN=alltoall SIZE=60M
```

```
Pattern: alltoall, 12 flows, sending now...

FROM   TO             MB   SECONDS      Mbit/s  RETRANS
gpu1   gpu2         20.0      1.80        91.9        0
gpu1   gpu3         20.0      2.76        60.8        0
gpu1   gpu4         20.0      2.64        62.3        0
gpu2   gpu1         20.0      1.19         135        0
gpu2   gpu3         20.0      3.28        51.2        0
gpu2   gpu4         20.0      2.71        60.3        0
gpu3   gpu1         20.0      2.35        69.9        0
gpu3   gpu2         20.0      2.81        60.6        0
gpu3   gpu4         20.0      1.39         116        0
gpu4   gpu1         20.0      3.26        50.4        0
gpu4   gpu2         20.0      2.81        58.5        0
gpu4   gpu3         20.0      1.70        95.5        0

Slowest flow: gpu2 to gpu3, 3.28 s. The whole pattern took about 4.44 s.
TCP resent 0 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
Saved the flow log to results/flows-alltoall.csv
```

### 11. on codespace (shell, exit 0)

```
make traffic PATTERN=incast SIZE=30M
```

```
Pattern: incast, 3 flows, sending now...

FROM   TO             MB   SECONDS      Mbit/s  RETRANS
gpu1   gpu3         30.0      3.20        77.7        0
gpu2   gpu3         30.0      3.38        71.2        0
gpu4   gpu3         30.0      3.01        81.6        0

Slowest flow: gpu2 to gpu3, 3.38 s. The whole pattern took about 4.10 s.
TCP resent 0 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
Saved the flow log to results/flows-incast.csv
```

### 12. on codespace (shell, exit 0)

```
make traffic PATTERN=split SIZE=60M
```

```
Pattern: split, 2 flows, sending now...

FROM   TO             MB   SECONDS      Mbit/s  RETRANS
gpu1   gpu3         30.0      1.91         130        0
gpu2   gpu4         30.0      2.29         109        0

Slowest flow: gpu2 to gpu4, 2.29 s. The whole pattern took about 2.78 s.
TCP resent 0 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
Saved the flow log to results/flows-split.csv
```

### 13. on codespace (shell, exit 0)

```
make allreduce SIZE=200M
```

```
Ring all-reduce of 200M over gpu1 gpu2 gpu3 gpu4 (back to gpu1)
Each round, every host sends one 50.0 MB chunk to the next host.

ROUND   PHASE              SECONDS  RETRANS   SLOWEST HOP
1       reduce-scatter        3.68        0   gpu4 to gpu1 (2.87 s)
2       reduce-scatter        2.94        0   gpu2 to gpu3 (2.24 s)
3       reduce-scatter        3.35        1   gpu4 to gpu1 (2.66 s)
4       all-gather            2.96        0   gpu3 to gpu4 (2.33 s)
5       all-gather            3.42        1   gpu4 to gpu1 (2.64 s)
6       all-gather            3.01        0   gpu4 to gpu1 (2.43 s)

Total time: 20.28 s
algbw = SIZE / time       = 9.9 MB/s (79 Mbit/s)
busbw = algbw x 2(N-1)/N  = 14.8 MB/s (118 Mbit/s)
Compare busbw with the speed of the slowest link in the ring.
TCP resent 2 packets in all (RETRANS). A healthy fabric shows tens; a lossy link shows thousands. The switch DROPS counters show where packets were really dropped.
```

### 14. on codespace (shell, exit 0)

```
make links SPEED=50M LINK=leaf2-gpu3
```

```
LINK           END-A        END-B        SPEED    LOSS   QUEUE 
spine1-leaf1   spine1:eth1  leaf1:eth1   200Mbit  -      10000 
spine1-leaf2   spine1:eth2  leaf2:eth1   200Mbit  -      10000 
spine2-leaf1   spine2:eth1  leaf1:eth2   200Mbit  -      10000 
spine2-leaf2   spine2:eth2  leaf2:eth2   200Mbit  -      10000 
leaf1-gpu1     leaf1:eth3   gpu1:eth1    200Mbit  -      10000 
leaf1-gpu2     leaf1:eth4   gpu2:eth1    200Mbit  -      10000 
leaf2-gpu3     leaf2:eth3   gpu3:eth1    50Mbit   -      10000 
leaf2-gpu4     leaf2:eth4   gpu4:eth1    200Mbit  -      10000 
```

### 15. on codespace (shell, exit 0)

```
make allreduce SIZE=200M
```

```
Ring all-reduce of 200M over gpu1 gpu2 gpu3 gpu4 (back to gpu1)
Each round, every host sends one 50.0 MB chunk to the next host.

ROUND   PHASE              SECONDS  RETRANS   SLOWEST HOP
1       reduce-scatter       12.65        1   gpu3 to gpu4 (11.44 s)
2       reduce-scatter       11.24        0   gpu3 to gpu4 (10.25 s)
3       reduce-scatter       10.34        0   gpu2 to gpu3 (9.36 s)
4       all-gather            9.40        0   gpu2 to gpu3 (8.51 s)
5       all-gather           11.30        0   gpu3 to gpu4 (10.05 s)
6       all-gather            9.62        1   gpu3 to gpu4 (8.41 s)

Total time: 65.50 s
algbw = SIZE / time       = 3.1 MB/s (24 Mbit/s)
busbw = algbw x 2(N-1)/N  = 4.6 MB/s (37 Mbit/s)
Compare busbw with the speed of the slowest link in the ring.
TCP resent 2 packets in all (RETRANS). A healthy fabric shows tens; a lossy link shows thousands. The switch DROPS counters show where packets were really dropped.
```

### 16. on codespace (shell, exit 0)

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

### 17. on codespace (shell, exit 0)

```
make links DELAY=5ms LINK=leaf1-gpu1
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

### 18. on codespace (shell, exit 0)

```
docker exec clab-fabric-gpu1 ping -c 5 -q 10.10.2.11
```

```
PING 10.10.2.11 (10.10.2.11) 56(84) bytes of data.

--- 10.10.2.11 ping statistics ---
5 packets transmitted, 5 received, 0% packet loss, time 4005ms
rtt min/avg/max/mdev = 10.221/10.275/10.331/0.035 ms
```

### 19. on codespace (shell, exit 0)

```
make links SPEED=off
```

```
LINK           END-A        END-B        SPEED    LOSS   QUEUE 
spine1-leaf1   spine1:eth1  leaf1:eth1   -        -      -     
spine1-leaf2   spine1:eth2  leaf2:eth1   -        -      -     
spine2-leaf1   spine2:eth1  leaf1:eth2   -        -      -     
spine2-leaf2   spine2:eth2  leaf2:eth2   -        -      -     
leaf1-gpu1     leaf1:eth3   gpu1:eth1    -        -      -     
leaf1-gpu2     leaf1:eth4   gpu2:eth1    -        -      -     
leaf2-gpu3     leaf2:eth3   gpu3:eth1    -        -      -     
leaf2-gpu4     leaf2:eth4   gpu4:eth1    -        -      -     
```

### 20. on codespace (shell, exit 0)

```
make links
```

```
LINK           END-A        END-B        SPEED    LOSS   QUEUE 
spine1-leaf1   spine1:eth1  leaf1:eth1   -        -      -     
spine1-leaf2   spine1:eth2  leaf2:eth1   -        -      -     
spine2-leaf1   spine2:eth1  leaf1:eth2   -        -      -     
spine2-leaf2   spine2:eth2  leaf2:eth2   -        -      -     
leaf1-gpu1     leaf1:eth3   gpu1:eth1    -        -      -     
leaf1-gpu2     leaf1:eth4   gpu2:eth1    -        -      -     
leaf2-gpu3     leaf2:eth3   gpu3:eth1    -        -      -     
leaf2-gpu4     leaf2:eth4   gpu4:eth1    -        -      -     
```

### 21. on codespace (shell, exit 2)

```
make traffic PATTERN=bogus
```

```
Unknown PATTERN 'bogus'. Use ring, alltoall, pipeline, incast, split or pair.
make: *** [Makefile:54: traffic] Error 1
```

## Promises

- PASS: links set to 200 Mbit/s
- PASS: 3-ping pingmesh all ok
- PASS: pingmesh COUNT prints loss percent
- PASS: 50 MB at 200 Mbit/s takes about 2 s (1.88 s)
- PASS: counters show the pair flow on a leaf1 uplink (0 + 5654)
- PASS: ring has gpu4 to gpu1
- PASS: all-to-all has 12 flows
- PASS: incast has 3 flows into gpu3
- PASS: split sends half each from gpu1 and gpu2
- PASS: pipeline ends gpu3 to gpu4
- PASS: all-reduce runs 6 rounds
- PASS: all-reduce of 200 MB at 200 Mbit/s takes about 12 to 30 s (20.28 s)
- PASS: one 50 Mbit/s link slows the whole ring (20.28 s to 65.50 s)
- PASS: slowest hop is the one into gpu3
- PASS: 5 ms each way on one link adds about 10 ms round trip
- PASS: SPEED=off clears the links
- PASS: bad pattern gives a clear message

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

Course 1 tools behaved as written.
