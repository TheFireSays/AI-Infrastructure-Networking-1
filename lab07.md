# Lab 07 test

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
make counters-clear
```

```
Counters cleared on spine1 spine2 leaf1 leaf2.
```

### 3. on codespace (shell, exit 0)

```
make traffic PATTERN=alltoall SIZE=150M
```

```
Pattern: alltoall, 12 flows, sending now...

FROM   TO             MB   SECONDS      Mbit/s  RETRANS
gpu1   gpu2         50.0      4.86        83.2        0
gpu1   gpu3         50.0      6.52        62.0        0
gpu1   gpu4         50.0      5.52        73.0        0
gpu2   gpu1         50.0      5.94        67.9        0
gpu2   gpu3         50.0      5.43        74.2        1
gpu2   gpu4         50.0      5.60        72.3        0
gpu3   gpu1         50.0      4.60        89.1        0
gpu3   gpu2         50.0      6.63        61.1        0
gpu3   gpu4         50.0      6.07        66.8        0
gpu4   gpu1         50.0      7.44        54.3        0
gpu4   gpu2         50.0      7.91        50.9        0
gpu4   gpu3         50.0      5.72        70.9        0

Slowest flow: gpu4 to gpu2, 7.91 s. The whole pattern took about 9.29 s.
TCP resent 1 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
Saved the flow log to results/flows-alltoall.csv
```

### 4. on codespace (shell, exit 0)

```
make counters
```

```
SWITCH  PORT        PEER          RX_PKTS      TX_PKTS    DROPS
spine1  Ethernet0   leaf1           26788         8961        0
spine1  Ethernet4   leaf2            8962        26789        0
spine2  Ethernet0   leaf1            8877        26839        0
spine2  Ethernet4   leaf2           26839         8877        0
leaf1   Ethernet0   spine1           8961        26788        0
leaf1   Ethernet4   spine2          26839         8877        0
leaf1   Ethernet8   gpu1            26710        26920        0
leaf1   Ethernet12  gpu2            26856        26783        0
leaf2   Ethernet0   spine1          26791         8964        0
leaf2   Ethernet4   spine2           8879        26841        0
leaf2   Ethernet8   gpu3            26913        26754        0
leaf2   Ethernet12  gpu4            26777        26802        0
```

### 5. on codespace (shell, exit 0)

```
make links SPEED=100M LINK=spine1-leaf1
```

```
LINK           END-A        END-B        SPEED    LOSS   QUEUE 
spine1-leaf1   spine1:eth1  leaf1:eth1   100Mbit  -      10000 
spine1-leaf2   spine1:eth2  leaf2:eth1   200Mbit  -      10000 
spine2-leaf1   spine2:eth1  leaf1:eth2   200Mbit  -      10000 
spine2-leaf2   spine2:eth2  leaf2:eth2   200Mbit  -      10000 
leaf1-gpu1     leaf1:eth3   gpu1:eth1    200Mbit  -      10000 
leaf1-gpu2     leaf1:eth4   gpu2:eth1    200Mbit  -      10000 
leaf2-gpu3     leaf2:eth3   gpu3:eth1    200Mbit  -      10000 
leaf2-gpu4     leaf2:eth4   gpu4:eth1    200Mbit  -      10000 
```

### 6. on codespace (shell, exit 0)

```
make links SPEED=100M LINK=spine2-leaf1
```

```
LINK           END-A        END-B        SPEED    LOSS   QUEUE 
spine1-leaf1   spine1:eth1  leaf1:eth1   100Mbit  -      10000 
spine1-leaf2   spine1:eth2  leaf2:eth1   200Mbit  -      10000 
spine2-leaf1   spine2:eth1  leaf1:eth2   100Mbit  -      10000 
spine2-leaf2   spine2:eth2  leaf2:eth2   200Mbit  -      10000 
leaf1-gpu1     leaf1:eth3   gpu1:eth1    200Mbit  -      10000 
leaf1-gpu2     leaf1:eth4   gpu2:eth1    200Mbit  -      10000 
leaf2-gpu3     leaf2:eth3   gpu3:eth1    200Mbit  -      10000 
leaf2-gpu4     leaf2:eth4   gpu4:eth1    200Mbit  -      10000 
```

### 7. on codespace (shell, exit 0)

```
make links SPEED=100M LINK=spine1-leaf2
```

```
LINK           END-A        END-B        SPEED    LOSS   QUEUE 
spine1-leaf1   spine1:eth1  leaf1:eth1   100Mbit  -      10000 
spine1-leaf2   spine1:eth2  leaf2:eth1   100Mbit  -      10000 
spine2-leaf1   spine2:eth1  leaf1:eth2   100Mbit  -      10000 
spine2-leaf2   spine2:eth2  leaf2:eth2   200Mbit  -      10000 
leaf1-gpu1     leaf1:eth3   gpu1:eth1    200Mbit  -      10000 
leaf1-gpu2     leaf1:eth4   gpu2:eth1    200Mbit  -      10000 
leaf2-gpu3     leaf2:eth3   gpu3:eth1    200Mbit  -      10000 
leaf2-gpu4     leaf2:eth4   gpu4:eth1    200Mbit  -      10000 
```

### 8. on codespace (shell, exit 0)

```
make links SPEED=100M LINK=spine2-leaf2
```

```
LINK           END-A        END-B        SPEED    LOSS   QUEUE 
spine1-leaf1   spine1:eth1  leaf1:eth1   100Mbit  -      10000 
spine1-leaf2   spine1:eth2  leaf2:eth1   100Mbit  -      10000 
spine2-leaf1   spine2:eth1  leaf1:eth2   100Mbit  -      10000 
spine2-leaf2   spine2:eth2  leaf2:eth2   100Mbit  -      10000 
leaf1-gpu1     leaf1:eth3   gpu1:eth1    200Mbit  -      10000 
leaf1-gpu2     leaf1:eth4   gpu2:eth1    200Mbit  -      10000 
leaf2-gpu3     leaf2:eth3   gpu3:eth1    200Mbit  -      10000 
leaf2-gpu4     leaf2:eth4   gpu4:eth1    200Mbit  -      10000 
```

### 9. on codespace (shell, exit 0)

```
make traffic PATTERN=alltoall SIZE=150M
```

```
Pattern: alltoall, 12 flows, sending now...

FROM   TO             MB   SECONDS      Mbit/s  RETRANS
gpu1   gpu2         50.0      4.19        97.2        0
gpu1   gpu3         50.0     10.71        37.9        1
gpu1   gpu4         50.0      7.93        51.5        0
gpu2   gpu1         50.0      2.67         152        0
gpu2   gpu3         50.0      6.17        65.0        0
gpu2   gpu4         50.0     14.94        27.1        1
gpu3   gpu1         50.0     12.29        33.2        0
gpu3   gpu2         50.0      8.12        50.0        1
gpu3   gpu4         50.0      2.65         152        0
gpu4   gpu1         50.0     13.40        29.9        0
gpu4   gpu2         50.0     12.45        32.3        0
gpu4   gpu3         50.0      4.00         101        0

Slowest flow: gpu2 to gpu4, 14.94 s. The whole pattern took about 16.05 s.
TCP resent 3 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
Saved the flow log to results/flows-alltoall.csv
```

### 10. on codespace (shell, exit 0)

```
make counters-clear
```

```
Counters cleared on spine1 spine2 leaf1 leaf2.
```

### 11. on codespace (shell, exit 0)

```
make allreduce SIZE=200M
```

```
Ring all-reduce of 200M over gpu1 gpu2 gpu3 gpu4 (back to gpu1)
Each round, every host sends one 50.0 MB chunk to the next host.

ROUND   PHASE              SECONDS  RETRANS   SLOWEST HOP
1       reduce-scatter        5.02        1   gpu4 to gpu1 (3.98 s)
2       reduce-scatter        4.70        1   gpu2 to gpu3 (3.74 s)
3       reduce-scatter        4.66        0   gpu4 to gpu1 (3.85 s)
4       all-gather            5.04        1   gpu4 to gpu1 (4.09 s)
5       all-gather            5.06        0   gpu4 to gpu1 (4.13 s)
6       all-gather            4.67        0   gpu4 to gpu1 (3.85 s)

Total time: 30.20 s
algbw = SIZE / time       = 6.6 MB/s (53 Mbit/s)
busbw = algbw x 2(N-1)/N  = 9.9 MB/s (79 Mbit/s)
Compare busbw with the speed of the slowest link in the ring.
TCP resent 3 packets in all (RETRANS). A healthy fabric shows tens; a lossy link shows thousands. The switch DROPS counters show where packets were really dropped.
```

### 12. on codespace (shell, exit 0)

```
make counters
```

```
SWITCH  PORT        PEER          RX_PKTS      TX_PKTS    DROPS
spine1  Ethernet0   leaf1           19784        20460        0
spine1  Ethernet4   leaf2           20461        19784        0
spine2  Ethernet0   leaf1           34022        34151        0
spine2  Ethernet4   leaf2           34155        34023        0
leaf1   Ethernet0   spine1          20460        19784        0
leaf1   Ethernet4   spine2          34151        34022        0
leaf1   Ethernet8   gpu1            53972        54281        0
leaf1   Ethernet12  gpu2            54151        54650        0
leaf2   Ethernet0   spine1          19785        20463        0
leaf2   Ethernet4   spine2          34023        34155        0
leaf2   Ethernet8   gpu3            54572        54123        0
leaf2   Ethernet12  gpu4            54255        53896        0
```

### 13. on codespace (shell, exit 0)

```
make counters-clear
```

```
Counters cleared on spine1 spine2 leaf1 leaf2.
```

### 14. on codespace (shell, exit 0)

```
make allreduce SIZE=200M RING="gpu1 gpu3 gpu2 gpu4"
```

```
Ring all-reduce of 200M over gpu1 gpu3 gpu2 gpu4 (back to gpu1)
Each round, every host sends one 50.0 MB chunk to the next host.

ROUND   PHASE              SECONDS  RETRANS   SLOWEST HOP
1       reduce-scatter        8.61        0   gpu2 to gpu4 (7.86 s)
2       reduce-scatter        8.59        0   gpu2 to gpu4 (7.87 s)
3       reduce-scatter        9.29        0   gpu4 to gpu1 (8.20 s)
4       all-gather            8.90        0   gpu4 to gpu1 (8.07 s)
5       all-gather            8.66        0   gpu2 to gpu4 (7.92 s)
6       all-gather            8.72        0   gpu2 to gpu4 (7.81 s)

Total time: 53.81 s
algbw = SIZE / time       = 3.7 MB/s (30 Mbit/s)
busbw = algbw x 2(N-1)/N  = 5.6 MB/s (45 Mbit/s)
Compare busbw with the speed of the slowest link in the ring.
TCP resent 0 packets in all (RETRANS). A healthy fabric shows tens; a lossy link shows thousands. The switch DROPS counters show where packets were really dropped.
```

### 15. on codespace (shell, exit 0)

```
make counters
```

```
SWITCH  PORT        PEER          RX_PKTS      TX_PKTS    DROPS
spine1  Ethernet0   leaf1           88019        34151        0
spine1  Ethernet4   leaf2           34151        88019        0
spine2  Ethernet0   leaf1           20349        73916        0
spine2  Ethernet4   leaf2           73917        20349        0
leaf1   Ethernet0   spine1          34151        88019        0
leaf1   Ethernet4   spine2          73916        20349        0
leaf1   Ethernet8   gpu1            53858        54411        0
leaf1   Ethernet12  gpu2            54505        53651        0
leaf2   Ethernet0   spine1          88019        34151        0
leaf2   Ethernet4   spine2          20350        73918        0
leaf2   Ethernet8   gpu3            54507        54557        0
leaf2   Ethernet12  gpu4            53556        53809        0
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

## Promises

- PASS: links table shows 200 Mbit/s
- PASS: all-to-all finished
- PASS: leaf1 uplinks carried the all-to-all (Ethernet0 26788, Ethernet4 8877)
- PASS: 2:1 uplinks: cross-leaf flow slower than local (gpu1>gpu2 97.2, gpu1>gpu3 37.9 Mbit/s)
- PASS: interleaved ring put about twice the packets on the uplinks (108424 vs 216437)
- PASS: all-reduce printed busbw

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

Lab 07 behaved as written.
