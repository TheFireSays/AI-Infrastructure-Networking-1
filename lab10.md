# Lab 10 test

## Sign-off

```
PASS  spine1: 2 BGP sessions up
PASS  spine2: 2 BGP sessions up
PASS  leaf1: 2 BGP sessions up
PASS  leaf2: 2 BGP sessions up
PASS  every fabric port is up
PASS  jumbo frames fit on every link
PASS  no lossy links, no lost pings between the racks
PASS  leaf1 has 2 paths to the other rack
PASS  leaf1 hashes on the 5-tuple
PASS  leaf2 has 2 paths to the other rack
PASS  leaf2 hashes on the 5-tuple

All checks passed. Ticket closed.
```

- PASS: fresh fabric with 5-tuple hash passes make grade STRICT=1
```
1. Jobs between the two racks got slower this morning
2. Big transfers between some GPUs hang; small ones work
3. All-reduce is much slower than yesterday and nothing is down
4. One of leaf1's uplinks is full while the other is nearly idle
5. leaf2 has only one way out
```

## Ticket 1

```
TICKET 1: Jobs between the two racks got slower this morning

Since this morning, transfers between gpu1 and gpu3 or gpu4 take longer.
Nothing is reported down. Nobody admits to changing anything.

Find the cause, fix it on the switches, then run: make grade
```

```
FAIL  spine1: 1 of 2 BGP sessions up
PASS  spine2: 2 BGP sessions up
PASS  leaf1: 2 BGP sessions up
FAIL  leaf2: 1 of 2 BGP sessions up
PASS  every fabric port is up
PASS  jumbo frames fit on every link
PASS  no lossy links, no lost pings between the racks
FAIL  leaf1 has 0 path(s) to the other rack, wants 2
PASS  leaf1 hashes on the 5-tuple
FAIL  leaf2 has 0 path(s) to the other rack, wants 2
PASS  leaf2 hashes on the 5-tuple

Some checks failed. Keep going.
```

- PASS: ticket 1: make grade fails while broken
```
PASS  spine1: 2 BGP sessions up
PASS  spine2: 2 BGP sessions up
PASS  leaf1: 2 BGP sessions up
PASS  leaf2: 2 BGP sessions up
PASS  every fabric port is up
PASS  jumbo frames fit on every link
PASS  no lossy links, no lost pings between the racks
PASS  leaf1 has 2 paths to the other rack
PASS  leaf1 hashes on the 5-tuple
PASS  leaf2 has 2 paths to the other rack
PASS  leaf2 hashes on the 5-tuple

All checks passed. Ticket closed.
```

- PASS: ticket 1: make grade passes after the fix
## Ticket 2

```
TICKET 2: Big transfers between some GPUs hang; small ones work

Large transfers between some GPU pairs stall or crawl.
Ping works between every pair. Our MPI test with 9 KB messages hangs
for some pairs and not others.

Find the cause, fix it on the switches, then run: make grade
```

```
PASS  spine1: 2 BGP sessions up
PASS  spine2: 2 BGP sessions up
PASS  leaf1: 2 BGP sessions up
PASS  leaf2: 2 BGP sessions up
PASS  every fabric port is up
FAIL  spine2-leaf2: MTU 1500 at spine2, 9100 at leaf2
PASS  no lossy links, no lost pings between the racks
PASS  leaf1 has 2 paths to the other rack
PASS  leaf1 hashes on the 5-tuple
PASS  leaf2 has 2 paths to the other rack
PASS  leaf2 hashes on the 5-tuple

Some checks failed. Keep going.
```

- PASS: ticket 2: make grade fails while broken
```
PASS  spine1: 2 BGP sessions up
PASS  spine2: 2 BGP sessions up
PASS  leaf1: 2 BGP sessions up
PASS  leaf2: 2 BGP sessions up
PASS  every fabric port is up
PASS  jumbo frames fit on every link
PASS  no lossy links, no lost pings between the racks
PASS  leaf1 has 2 paths to the other rack
PASS  leaf1 hashes on the 5-tuple
PASS  leaf2 has 2 paths to the other rack
PASS  leaf2 hashes on the 5-tuple

All checks passed. Ticket closed.
```

- PASS: ticket 2: make grade passes after the fix
## Ticket 3

```
TICKET 3: All-reduce is much slower than yesterday and nothing is down

The nightly all-reduce test is much slower than last week.
Every link is up, every BGP session is up, make pingmesh is all ok.

Find the cause, fix it on the switches, then run: make grade
```

```
PASS  spine1: 2 BGP sessions up
PASS  spine2: 2 BGP sessions up
PASS  leaf1: 2 BGP sessions up
PASS  leaf2: 2 BGP sessions up
PASS  every fabric port is up
PASS  jumbo frames fit on every link
FAIL  spine2-leaf1 is set to lose packets (loss 3% at spine2)
FAIL  spine2-leaf1 is set to lose packets (loss 3% at leaf1)
FAIL  gpu1 to gpu3 lost 3% of 100 pings
FAIL  gpu1 to gpu4 lost 5% of 100 pings
FAIL  gpu2 to gpu3 lost 5% of 100 pings
FAIL  gpu2 to gpu4 lost 3% of 100 pings
PASS  leaf1 has 2 paths to the other rack
PASS  leaf1 hashes on the 5-tuple
PASS  leaf2 has 2 paths to the other rack
PASS  leaf2 hashes on the 5-tuple

Some checks failed. Keep going.
```

- PASS: ticket 3: make grade fails while broken
```
PASS  spine1: 2 BGP sessions up
PASS  spine2: 2 BGP sessions up
PASS  leaf1: 2 BGP sessions up
PASS  leaf2: 2 BGP sessions up
PASS  every fabric port is up
PASS  jumbo frames fit on every link
PASS  no lossy links, no lost pings between the racks
PASS  leaf1 has 2 paths to the other rack
PASS  leaf1 hashes on the 5-tuple
PASS  leaf2 has 2 paths to the other rack
PASS  leaf2 hashes on the 5-tuple

All checks passed. Ticket closed.
```

- PASS: ticket 3: make grade passes after the fix
## Ticket 4

```
TICKET 4: One of leaf1's uplinks is full while the other is nearly idle

Monitoring shows one of leaf1's uplinks near full during jobs and the
other almost idle. Both spines are healthy.

Find the cause, fix it on the switches, then run: make grade
```

```
PASS  spine1: 2 BGP sessions up
PASS  spine2: 2 BGP sessions up
PASS  leaf1: 2 BGP sessions up
PASS  leaf2: 2 BGP sessions up
PASS  every fabric port is up
PASS  jumbo frames fit on every link
PASS  no lossy links, no lost pings between the racks
PASS  leaf1 has 2 paths to the other rack
FAIL  leaf1 hashes on addresses only (policy 0); big flows will collide
PASS  leaf2 has 2 paths to the other rack
FAIL  leaf2 hashes on addresses only (policy 0); big flows will collide

Some checks failed. Keep going.
```

- PASS: ticket 4: make grade fails while broken
net.ipv4.fib_multipath_hash_policy = 1
net.ipv4.fib_multipath_hash_policy = 1
```
PASS  spine1: 2 BGP sessions up
PASS  spine2: 2 BGP sessions up
PASS  leaf1: 2 BGP sessions up
PASS  leaf2: 2 BGP sessions up
PASS  every fabric port is up
PASS  jumbo frames fit on every link
PASS  no lossy links, no lost pings between the racks
PASS  leaf1 has 2 paths to the other rack
PASS  leaf1 hashes on the 5-tuple
PASS  leaf2 has 2 paths to the other rack
PASS  leaf2 hashes on the 5-tuple

All checks passed. Ticket closed.
```

- PASS: ticket 4: make grade passes after the fix
## Ticket 5

```
TICKET 5: leaf2 has only one way out

leaf2 seems to have lost a path. Jobs still run, a bit slower.

Find the cause, fix it on the switches, then run: make grade
```

```
FAIL  spine1: 1 of 2 BGP sessions up
PASS  spine2: 2 BGP sessions up
PASS  leaf1: 2 BGP sessions up
PASS  leaf2: 2 BGP sessions up
FAIL  spine1 Ethernet4 (to leaf2) is down
FAIL  leaf2 Ethernet0 (to spine1) is down
PASS  jumbo frames fit on every link
PASS  no lossy links, no lost pings between the racks
FAIL  leaf1 has 0 path(s) to the other rack, wants 2
PASS  leaf1 hashes on the 5-tuple
PASS  leaf2 has 2 paths to the other rack
PASS  leaf2 hashes on the 5-tuple

Some checks failed. Keep going.
```

- PASS: ticket 5: make grade fails while broken
```
PASS  spine1: 2 BGP sessions up
PASS  spine2: 2 BGP sessions up
PASS  leaf1: 2 BGP sessions up
PASS  leaf2: 2 BGP sessions up
PASS  every fabric port is up
PASS  jumbo frames fit on every link
PASS  no lossy links, no lost pings between the racks
PASS  leaf1 has 2 paths to the other rack
PASS  leaf1 hashes on the 5-tuple
PASS  leaf2 has 2 paths to the other rack
PASS  leaf2 hashes on the 5-tuple

All checks passed. Ticket closed.
```

- PASS: ticket 5: make grade passes after the fix
```

Total time: 18.08 s
algbw = SIZE / time       = 11.1 MB/s (88 Mbit/s)
busbw = algbw x 2(N-1)/N  = 16.6 MB/s (133 Mbit/s)
Compare busbw with the speed of the slowest link in the ring.
TCP resent 3 packets in all (RETRANS). A healthy fabric shows tens; a lossy link shows thousands. The switch DROPS counters show where packets were really dropped.
```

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

Lab 10 behaved as written.
