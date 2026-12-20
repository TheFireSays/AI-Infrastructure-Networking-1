# Lab 08 test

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
make traffic PATTERN=incast SIZE=50M
```

```
Pattern: incast, 3 flows, sending now...

FROM   TO             MB   SECONDS      Mbit/s  RETRANS
gpu1   gpu3         50.0      5.97        68.2        0
gpu2   gpu3         50.0      5.68        71.5        0
gpu4   gpu3         50.0      5.30        77.2        0

Slowest flow: gpu1 to gpu3, 5.97 s. The whole pattern took about 6.65 s.
TCP resent 0 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
Saved the flow log to results/flows-incast.csv
```

### 4. on codespace (shell, exit 0)

```
make counters
```

```
SWITCH  PORT        PEER          RX_PKTS      TX_PKTS    DROPS
spine1  Ethernet0   leaf1               1            1        0
spine1  Ethernet4   leaf2               1            0        0
spine2  Ethernet0   leaf1           11409         6834        0
spine2  Ethernet4   leaf2            6834        11409        0
leaf1   Ethernet0   spine1              1            1        0
leaf1   Ethernet4   spine2           6834        11409        0
leaf1   Ethernet8   gpu1             5706         3426        0
leaf1   Ethernet12  gpu2             5703         3408        0
leaf2   Ethernet0   spine1              0            1        0
leaf2   Ethernet4   spine2          11409         6834        0
leaf2   Ethernet8   gpu3            10271        17154        0
leaf2   Ethernet12  gpu4             5744         3437        0
```

### 5. on codespace (shell, exit 0)

```
make links QUEUE=100 LINK=leaf2-gpu3
```

```
LINK           END-A        END-B        SPEED    LOSS   QUEUE 
spine1-leaf1   spine1:eth1  leaf1:eth1   200Mbit  -      10000 
spine1-leaf2   spine1:eth2  leaf2:eth1   200Mbit  -      10000 
spine2-leaf1   spine2:eth1  leaf1:eth2   200Mbit  -      10000 
spine2-leaf2   spine2:eth2  leaf2:eth2   200Mbit  -      10000 
leaf1-gpu1     leaf1:eth3   gpu1:eth1    200Mbit  -      10000 
leaf1-gpu2     leaf1:eth4   gpu2:eth1    200Mbit  -      10000 
leaf2-gpu3     leaf2:eth3   gpu3:eth1    200Mbit  -      100   
leaf2-gpu4     leaf2:eth4   gpu4:eth1    200Mbit  -      10000 
```

### 6. on codespace (shell, exit 0)

```
make counters-clear
```

```
Counters cleared on spine1 spine2 leaf1 leaf2.
```

### 7. on codespace (shell, exit 0)

```
make traffic PATTERN=incast SIZE=50M
```

```
Pattern: incast, 3 flows, sending now...

FROM   TO             MB   SECONDS      Mbit/s  RETRANS
gpu1   gpu3         50.0      5.82        68.8        9
gpu2   gpu3         50.0      5.45        74.2        8
gpu4   gpu3         50.0      5.88        68.3       15

Slowest flow: gpu4 to gpu3, 5.88 s. The whole pattern took about 6.32 s.
TCP resent 32 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
Saved the flow log to results/flows-incast.csv
```

### 8. on codespace (shell, exit 0)

```
make counters
```

```
SWITCH  PORT        PEER          RX_PKTS      TX_PKTS    DROPS
spine1  Ethernet0   leaf1               0            0        0
spine1  Ethernet4   leaf2               3            3        0
spine2  Ethernet0   leaf1           11085         6515        0
spine2  Ethernet4   leaf2            6517        11086        0
leaf1   Ethernet0   spine1              0            0        0
leaf1   Ethernet4   spine2           6515        11085        0
leaf1   Ethernet8   gpu1             5538         3227        0
leaf1   Ethernet12  gpu2             5547         3288        0
leaf2   Ethernet0   spine1              3            3        0
leaf2   Ethernet4   spine2          11086         6517        0
leaf2   Ethernet8   gpu3             9768        16620       31
leaf2   Ethernet12  gpu4             5538         3256        0
```

### 9. on codespace (shell, exit 0)

```
make links QUEUE=10000 LINK=leaf2-gpu3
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

### 10. on codespace (shell, exit 0)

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

### 11. on codespace (shell, exit 0)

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

- PASS: deep queue: incast took about 6 s (took 6.65 s)
- PASS: deep queue: no drops at leaf2 Ethernet8 (0)
- PASS: leaf2 Ethernet8 sent more than leaf1 Ethernet8 (17154 vs 3426)
- PASS: links table shows a 100-packet queue
- PASS: short queue: drops at leaf2 Ethernet8 (31)
- PASS: short queue: senders retransmitted (32)
- PASS: no drops on the spines (0)
- PASS: short queue: incast still about 6 s (took 6.32 s)
- PASS: queue back to 10000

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

Lab 08 behaved as written.
