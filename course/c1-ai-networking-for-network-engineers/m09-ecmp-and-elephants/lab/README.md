# Lab 9: Elephants, collisions and hot links

**Time:** about 1.5 hours. **Needs:** your lab codespace with the finished fabric (`make up`), and your AI calculator kit or the [manual worksheet](../../m00-start-here/lab/manual-worksheet.md).

This lab wraps two labs from the fabric: [Lab 6B, ECMP](../../../../labs/04-ecmp/README.md) and [Lab 9A, Load balancing a training job](../../../../labs/07-load-balancing/README.md). Follow their steps on the switches; this page tells you which parts to do, adds the module's questions and has the answer key.

> **What this lab can and can't show.** The switches run real SONiC and FRR, so the BGP, ECMP and hash configuration is real, and so is the way two flows end up on one uplink. Links run at a few hundred Mbit/s, set by Linux netem in the codespace, and SONiC-VS forwards in software. So the lab teaches contention and how to prove it from counters. It isn't evidence of a switch chip's hash seeds, adaptive routing, flowlet or packet spraying, or GPU job performance.

## What

You'll watch ECMP place one flow and then many, change the hash, run job-shaped traffic with real link speeds, find a hot uplink from counters, oversubscribe the uplinks, and see how ring order changes what crosses the spines.

## Why

This is the most common "the network is slow" ticket on an AI fabric: nothing is down, nothing is dropping, and the job is still slow because two big flows share one link. You'll learn to prove it from evidence, and to know which fix is yours to make.

## How

### Part 1: Predict

With the manual worksheet (calculation 9), before you start:

1. Four flows leave leaf1 on two uplinks, placed at random. What's the chance they split two and two?
2. Eight flows on eight paths. What's the chance each gets its own path? How often does the busiest path carry three or more?

### Part 2: One hash, many flows

Do Lab 6B parts 1 to 4. Then:

3. In part 3, 16 flows from gpu1 to gpu3 all took one uplink. Why?
4. In part 4, with hash policy 1, one flow still used one uplink. Why can no hash split a single flow?
5. In part 4, did the replies come back on the same uplink the flow left on? Whose hash chose that?

Do Lab 6B part 5 too, then `make reset` so you start the next part from the plain fabric.

### Part 3: A job's flows, and where they went

Do Lab 9A parts 1 and 2. Then:

6. Write down each of leaf1's uplinks' share of `TX_PKTS`. Did the four cross-leaf flows split two and two?
7. Which flow was slowest in the flow log? Did it cross the busier uplink?

Run part 2 two more times. The split stays the same: after `make reset` the leaves hash only the IP addresses (policy 0), and each flow has the same addresses every run. Now set hash policy 1 on both leaves, from the codespace terminal, and run part 2 twice more:

```
for s in leaf1 leaf2; do docker exec clab-fabric-$s sysctl -w net.ipv4.fib_multipath_hash_policy=1; done
```

Now a different split each time is normal: each run's TCP flows get new source ports, and the hash includes them.

### Part 4: Oversubscribe

Do Lab 9A part 3. Then:

8. Inside-leaf flows (gpu1 to gpu2, gpu3 to gpu4) didn't slow down. By how much did the cross-leaf flows slow down? What did the 2:1 ratio predict?
9. How would you tell this apart from a collision, using only the counters?

### Part 5: Placement

Do Lab 9A parts 4 and 5. Then:

10. Add up `TX_PKTS` on the four leaf uplinks for each ring. How many times more did the interleaved ring put on the spines? Which run finished first?
11. A scheduler gives a job gpu1 and gpu3 for one tenant and gpu2 and gpu4 for another, and each tenant runs a ring of two. What crosses the spines? What would you suggest?

Finish with `make reset`.

## Answer key

1. 6 in 16, or 37.5%. Of the 16 ways four flows can land on two uplinks, six split two and two.
2. 8! ÷ 8⁸ = 40,320 ÷ 16,777,216, about 0.24%. The busiest path carries three or more about half the time (about 50%).
3. The switch hashed only the IP addresses (policy 0), and every flow from gpu1 to gpu3 has the same two addresses.
4. Every packet of one flow has the same five-tuple, so it hashes the same. That's what keeps the flow's packets in order.
5. Not necessarily. The replies come back through whichever spine leaf2's hash chose. The two directions of a flow can take different spines.
6. Your numbers will vary. Two and two happens only a bit more than a third of the time, so a three and one split is the most common single result (half the time).
7. Usually yes: the slowest flow shared an uplink with more traffic. If it didn't, look at the receiving side: a flow can also be slowed where it shares a host's link.
8. Roughly in half, matching 2:1. The course's runs saw cross-leaf flows drop from about 50 to 96 Mbit/s to about 29 to 68 Mbit/s, while same-leaf flows ran at about 112 to 142 Mbit/s.
9. Oversubscription: both uplinks busy, about equally, and every cross-leaf flow slow. Collision: one uplink much busier than the other.
10. About twice as much. The ring in order finished first, because only two of its four hops crossed the spines.
11. Every hop crosses the spines, because each tenant's two GPUs are on different leaves. Give each tenant two GPUs on the same leaf: gpu1 and gpu2, gpu3 and gpu4.
