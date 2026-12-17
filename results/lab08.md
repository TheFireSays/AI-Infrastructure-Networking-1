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
gpu1   gpu3         50.0      5.44        74.2        0
gpu2   gpu3         50.0      5.94        67.9        0
gpu4   gpu3         50.0      4.66        87.7        0

Slowest flow: gpu2 to gpu3, 5.94 s. The whole pattern took about 6.52 s.
TCP resent 0 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
Saved the flow log to results/flows-incast.csv
```

### 4. on codespace (shell, exit 0)

```
make counters
```

```
SWITCH  PORT        PEER          RX_PKTS      TX_PKTS    DROPS
spine1  Ethernet0   leaf1           11318            0        0
spine1  Ethernet4   leaf2               1        11318        0
spine2  Ethernet0   leaf1               1         6764        0
spine2  Ethernet4   leaf2            6764            0        0
leaf1   Ethernet0   spine1              0        11317        0
leaf1   Ethernet4   spine2           6764            1        0
leaf1   Ethernet8   gpu1             5658         3402        0
leaf1   Ethernet12  gpu2             5659         3363        0
leaf2   Ethernet0   spine1          11317            1        0
leaf2   Ethernet4   spine2              0         6765        0
leaf2   Ethernet8   gpu3            10213        17055        0
leaf2   Ethernet12  gpu4             5739         3450        0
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
gpu1   gpu3         50.0      5.96        67.6        9
gpu2   gpu3         50.0      5.72        70.2        8
gpu4   gpu3         50.0      5.45        73.9        8

Slowest flow: gpu1 to gpu3, 5.96 s. The whole pattern took about 6.26 s.
TCP resent 25 packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped.
Saved the flow log to results/flows-incast.csv
```

### 8. on codespace (shell, exit 0)

```
make counters
```

```
SWITCH  PORT        PEER          RX_PKTS      TX_PKTS    DROPS
spine1  Ethernet0   leaf1           11134            1        0
spine1  Ethernet4   leaf2               2        11136        0
spine2  Ethernet0   leaf1               1         6507        0
spine2  Ethernet4   leaf2            6508            3        0
leaf1   Ethernet0   spine1              1        11134        0
leaf1   Ethernet4   spine2           6507            1        0
leaf1   Ethernet8   gpu1             5580         3286        0
leaf1   Ethernet12  gpu2             5554         3221        0
leaf2   Ethernet0   spine1          11137            4        0
leaf2   Ethernet4   spine2              3         6508        0
leaf2   Ethernet8   gpu3             9825        16677       25
leaf2   Ethernet12  gpu4             5544         3321        0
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

- PASS: deep queue: incast took about 6 s (took 6.52 s)
- PASS: deep queue: no drops at leaf2 Ethernet8 (0)
- PASS: leaf2 Ethernet8 sent more than leaf1 Ethernet8 (17055 vs 3402)
- PASS: links table shows a 100-packet queue
- PASS: short queue: drops at leaf2 Ethernet8 (25)
- PASS: short queue: senders retransmitted (25)
- PASS: no drops on the spines (0)
- PASS: short queue: incast still about 6 s (took 6.26 s)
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
