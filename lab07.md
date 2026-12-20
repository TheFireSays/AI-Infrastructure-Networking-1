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
gpu1   gpu2         50.0      5.50        72.8        0
gpu1   gpu3         50.0      5.75        70.1        0
gpu1   gpu4         50.0      6.05        66.3        0
gpu2   gpu1         50.0      5.89        69.1        0
gpu2   gpu3         50.0      4.97        81.1        0
gpu2   gpu4         50.0      6.42        63.2        0
gpu3   gpu1         50.0      6.20        65.0        0
gpu3   gpu2         50.0      7.23        55.8        0
gpu3   gpu4         50.0      5.21        77.1        0
gpu4   gpu1         50.0      6.34        63.7        0
gpu4   gpu2         50.0      6.88        58.3        0
gpu4   gpu3         50.0      5.93        67.8        0

Slowest flow: gpu3 to gpu2, 7.23 s. The whole pattern took about 8.11 s.
TCP resent 0 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
Saved the flow log to results/flows-alltoall.csv
```

### 4. on codespace (shell, exit 0)

```
make counters
```

```
SWITCH  PORT        PEER          RX_PKTS      TX_PKTS    DROPS
spine1  Ethernet0   leaf1           17788        17764        0
spine1  Ethernet4   leaf2           17763        17787        0
spine2  Ethernet0   leaf1           17768        17811        0
spine2  Ethernet4   leaf2           17811        17768        0
leaf1   Ethernet0   spine1          17764        17788        0
leaf1   Ethernet4   spine2          17811        17768        0
leaf1   Ethernet8   gpu1            26609        26870        0
leaf1   Ethernet12  gpu2            26836        26595        0
leaf2   Ethernet0   spine1          17787        17763        0
leaf2   Ethernet4   spine2          17768        17811        0
leaf2   Ethernet8   gpu3            26664        26804        0
leaf2   Ethernet12  gpu4            26799        26641        0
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
gpu1   gpu2         50.0      4.75        85.2        0
gpu1   gpu3         50.0      8.24        48.6        1
gpu1   gpu4         50.0      7.70        53.0        0
gpu2   gpu1         50.0      2.99         134        0
gpu2   gpu3         50.0      8.94        45.5        1
gpu2   gpu4         50.0      8.93        45.3        0
gpu3   gpu1         50.0      8.58        46.9        0
gpu3   gpu2         50.0      8.50        48.3        0
gpu3   gpu4         50.0      3.21         125        0
gpu4   gpu1         50.0      9.37        43.5        0
gpu4   gpu2         50.0      9.99        40.6        0
gpu4   gpu3         50.0      3.74         108        0

Slowest flow: gpu4 to gpu2, 9.99 s. The whole pattern took about 11.25 s.
TCP resent 2 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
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
1       reduce-scatter        4.55        0   gpu4 to gpu1 (3.79 s)
2       reduce-scatter        4.57        1   gpu2 to gpu3 (3.80 s)
3       reduce-scatter        4.52        1   gpu4 to gpu1 (3.84 s)
4       all-gather            4.76        0   gpu4 to gpu1 (3.89 s)
5       all-gather            4.77        1   gpu4 to gpu1 (3.95 s)
6       all-gather            4.82        0   gpu4 to gpu1 (3.90 s)

Total time: 28.78 s
algbw = SIZE / time       = 6.9 MB/s (56 Mbit/s)
busbw = algbw x 2(N-1)/N  = 10.4 MB/s (83 Mbit/s)
Compare busbw with the speed of the slowest link in the ring.
TCP resent 3 packets in all (RETRANS). A healthy fabric shows tens; a lossy link shows thousands. The switch DROPS counters show where packets were really dropped.
```

### 12. on codespace (shell, exit 0)

```
make counters
```

```
SWITCH  PORT        PEER          RX_PKTS      TX_PKTS    DROPS
spine1  Ethernet0   leaf1           20790        35683        0
spine1  Ethernet4   leaf2           35682        20788        0
spine2  Ethernet0   leaf1           34040        20419        0
spine2  Ethernet4   leaf2           20420        34041        0
leaf1   Ethernet0   spine1          33988        19698        0
leaf1   Ethernet4   spine2          20419        34040        0
leaf1   Ethernet8   gpu1            53970        54134        0
leaf1   Ethernet12  gpu2            54187        54693        0
leaf2   Ethernet0   spine1          19697        33987        0
leaf2   Ethernet4   spine2          34041        20420        0
leaf2   Ethernet8   gpu3            54536        54077        0
leaf2   Ethernet12  gpu4            54023        53815        0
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
1       reduce-scatter        5.00        2   gpu2 to gpu4 (4.37 s)
2       reduce-scatter        5.29        2   gpu1 to gpu3 (4.49 s)
3       reduce-scatter        4.98        2   gpu1 to gpu3 (4.35 s)
4       all-gather            4.98        2   gpu1 to gpu3 (4.25 s)
5       all-gather            5.03        2   gpu2 to gpu4 (4.37 s)
6       all-gather            5.06        1   gpu1 to gpu3 (4.34 s)

Total time: 31.13 s
algbw = SIZE / time       = 6.4 MB/s (51 Mbit/s)
busbw = algbw x 2(N-1)/N  = 9.6 MB/s (77 Mbit/s)
Compare busbw with the speed of the slowest link in the ring.
TCP resent 11 packets in all (RETRANS). A healthy fabric shows tens; a lossy link shows thousands. The switch DROPS counters show where packets were really dropped.
```

### 15. on codespace (shell, exit 0)

```
make counters
```

```
SWITCH  PORT        PEER          RX_PKTS      TX_PKTS    DROPS
spine1  Ethernet0   leaf1           54259        54156        0
spine1  Ethernet4   leaf2           54155        54260        0
spine2  Ethernet0   leaf1           54434        54256        0
spine2  Ethernet4   leaf2           54256        54433        0
leaf1   Ethernet0   spine1          54156        54259        0
leaf1   Ethernet4   spine2          54256        54434        0
leaf1   Ethernet8   gpu1            54183        54091        0
leaf1   Ethernet12  gpu2            54508        54319        0
leaf2   Ethernet0   spine1          54261        54157        0
leaf2   Ethernet4   spine2          54434        54259        0
leaf2   Ethernet8   gpu3            54256        54433        0
leaf2   Ethernet12  gpu4            54155        54258        0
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
- PASS: leaf1 uplinks carried the all-to-all (Ethernet0 17788, Ethernet4 17768)
- PASS: 2:1 uplinks: cross-leaf flow slower than local (gpu1>gpu2 85.2, gpu1>gpu3 48.6 Mbit/s)
- PASS: interleaved ring put about twice the packets on the uplinks (108145 vs 217109)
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
