# Lab 9A: Load balancing a training job

*Course 1 calls this Lab 9A. In this repo it's the folder `labs/07-load-balancing`.*

**Time:** about 60 minutes. **Starts from:** the finished fabric (`make up`).
**Course 1, module 9.** Do Lab 6B first: this lab builds on its hashing.

## What

In Lab 6B you watched ECMP place one flow, then sixteen. A training job sits in
between: a few large flows that all start together and all have to finish
before the next step. In this lab you run job-shaped traffic across the fabric,
read every port's counters in one table, and measure three things a fabric
designer controls: how the hash spreads the job's flows, what oversubscribed
uplinks cost, and how the order of GPUs in a ring changes how much traffic
crosses the spines at all.

## Why

A job's step finishes when its slowest flow finishes. Two big flows hashed onto
one uplink make one slow flow, and every GPU waits for it. Oversubscription is
a bet that not every host sends across the spines at once, and a collective
is the one workload where they do. Ring order is the cheapest fix of all: NCCL
and every serious scheduler try to keep neighbors in the ring on the same
leaf, so the expensive hops are as few as possible. These are the levers you
will argue about with the people who run the jobs.

## How

Everything runs from the codespace terminal. Lab 6B runs from a shell on a
switch; here the `make` commands reach into the switches and hosts for you.

### Part 1: Give the links a real speed

The virtual links in this lab run as fast as the codespace's CPU can copy
packets, which changes from run to run. Set every link to 200 Mbit/s so every
measurement is repeatable:

<!-- on: codespace shell -->
```
make links SPEED=200M
```

The table shows each link, its two ends and its speed. Every link is now
1:1: each leaf takes 2 × 200 Mbit/s from its hosts and has 2 × 200 Mbit/s
of uplinks to the spines.

### Part 2: An all-to-all, and where its flows went

An all-to-all is the mixture-of-experts pattern: every GPU sends a share of its
data to every other GPU. With four hosts that is twelve flows. Four of them
leave leaf1 for leaf2 (gpu1 and gpu2 to gpu3 and gpu4), and four come back.

Predict before you run it:

1. leaf1 has four flows to place on two uplinks. If the hash places each one
   at random, what is the chance they split two and two? (Your calculator kit
   can check you: ask it.)

<!-- on: codespace shell -->
```
make counters-clear
make traffic PATTERN=alltoall SIZE=150M
make counters
```

The flow log shows each flow's time. The counter table shows, for every port,
the packets in and out. Find leaf1's uplinks (`Ethernet0` to spine1,
`Ethernet4` to spine2) and compare their `TX_PKTS`.

2. Did your four flows split two and two? Write down the share each uplink
   carried. Is the slowest flow in the log one that crossed the busier uplink?

The answer to question 1 is 6 in 16, or 37.5%. Most of the time a job this
small is unbalanced, and nothing is broken. This is why AI fabrics add entropy
(Lab 6B), spray packets, or schedule flows onto paths.

### Part 3: Oversubscribe the uplinks

Halve the uplinks. Now each leaf takes 400 Mbit/s from its hosts and has
200 Mbit/s up: 2:1 oversubscription, a common design for general-purpose
clusters.

<!-- on: codespace shell -->
```
make links SPEED=100M LINK=spine1-leaf1
make links SPEED=100M LINK=spine2-leaf1
make links SPEED=100M LINK=spine1-leaf2
make links SPEED=100M LINK=spine2-leaf2
make traffic PATTERN=alltoall SIZE=150M
```

3. The flows inside a leaf (gpu1 to gpu2, gpu3 to gpu4) didn't slow down. By
   how much did the flows that cross the spines slow down? Compare with what the
   ratio predicts.

### Part 4: Ring order decides how much crosses the spines

`make allreduce` runs a ring all-reduce over the four hosts the way NCCL does:
six rounds, each host sending one chunk to the next host in the ring. The
default ring is gpu1, gpu2, gpu3, gpu4 and back to gpu1. Two of its four hops
stay inside a leaf.

<!-- on: codespace shell -->
```
make counters-clear
make allreduce SIZE=200M
make counters
```

Now interleave the ring, so that every hop crosses the spines:

<!-- on: codespace shell -->
```
make counters-clear
make allreduce SIZE=200M RING="gpu1 gpu3 gpu2 gpu4"
make counters
```

4. Add up `TX_PKTS` on the four leaf uplinks for each run. How many times more
   traffic did the interleaved ring put on the spines? Which run finished first?

Same job, same bytes, same fabric: only the placement changed, and the spines
carried twice the traffic. A scheduler that ignores the topology does this to
every job. NCCL reads the topology for the same reason (Course 1, module 3).

### Part 5: Put it back

<!-- on: codespace shell -->
```
make links SPEED=200M
make check
```

## Check yourself

- Why does a job with few, large flows balance worse than web traffic?
- A leaf has 32 ports down to GPUs and 16 up. What is its oversubscription
  ratio, and what share of line rate can every GPU send across the spines at
  once?
- Name two ways to keep a ring's hops inside a leaf.
