# Lab 11: Tails, stragglers and a gray link

**Time:** about 1.5 hours. **Needs:** your lab codespace with the finished fabric (`make up`), and your AI calculator kit or the [manual worksheet](../../m00-start-here/lab/manual-worksheet.md).

Part 1 is new. Parts 2 to 6 wrap [Lab 11A, Find and drain a gray link](../../../../labs/09-gray-link/README.md) from the fabric: follow its steps, and answer this page's questions. The answer key is at the end.

> **What this lab can and can't show.** The gray link is loss added with Linux netem, and the round-trip times include the codespace's own scheduling, so they're far longer than a real fabric's microseconds. The lab teaches the method: find the link from three directions, drain it, measure the recovery and return it. It isn't evidence of real optics or FEC errors, hardware-speed BFD, or GPU stragglers.

## What

You'll measure a latency tail on your own fabric, then work a real ticket: a job got slow, nothing is down, and you find the one lossy link, drain it, measure the recovery and return it to service.

## Why

This is the operator's main job on an AI fabric. 11.2 says why: with many GPUs, one bad link sets the speed of everything. The method you practice here is the one large operators automate.

## How

### Part 1: Your fabric's tail

If you've come back to a stopped codespace, run `make restore` (or `make up` if you didn't save) and then `make check` first: the fabric doesn't survive a stop, and pings fail until `make check` passes.

<!-- on: codespace shell -->
```
make links SPEED=200M
docker exec clab-fabric-gpu1 ping -c 1000 -i 0.01 -q 10.10.3.11
docker exec clab-fabric-gpu1 ping -c 1000 -i 0.01 10.10.3.11 | grep -o 'time=[0-9.]*' | cut -d= -f2 > rtt.txt
```

Paste the contents of `rtt.txt` into your AI assistant with the kit, and ask for the mean, p50, p99, p99.9 and max. Without an assistant, use calculation 11 of the manual worksheet: `sort -n rtt.txt | sed -n '500p;990p;999p'` prints the p50, p99 and p99.9.

1. How many times the p50 is the p99.9? Is the mean closer to the p50 or the p99?
2. With the kit: if a step has 1,000 flows and each has a 1% chance of hitting the p99, how often does a step see at least one?

### Part 2: The ticket

Do Lab 11A parts 1 and 2. Write down the baseline all-reduce time and `RETRANS`, and read the ticket.

### Part 3: Measure from the edge

Do Lab 11A part 3. Then:

3. How much slower is the all-reduce? What do `make check` and the 3-ping pingmesh say?
4. What does the 300-ping pingmesh show that the 3-ping one couldn't?

### Part 4: Narrow it down, and confirm

Do Lab 11A parts 4 and 5. Then:

5. Tracing each lossy pair from both ends, which spine do they all cross, and from which leaf? Which link is left?
6. Which port shows drops? Does it agree with question 5?

### Part 5: Drain

Before you drain, check that the links that stay up can carry the traffic (calculation 11 of the manual worksheet, or ask the kit). The lab's job is far below link speed, so use a production case:

7. In production, this leaf's two 400G uplinks each carry 180 Gb/s. After the drain, what does the remaining uplink carry, at what utilization, and with how much headroom? Would you drain now, and what would make you stop?

Then do Lab 11A part 6, and answer:

8. Is the all-reduce back near its baseline? What did you give up?
9. Why shut the BGP neighbor before the port?

### Part 6: Repair and return to service

Do Lab 11A part 7. Then:

10. What test did you pass before returning the link? Why not just bring the port up?

Finish with `make reset`.

## Answer key

1. On a lightly loaded virtual fabric, typically several times: the p99.9 sits well above the p50, and the max further still. The mean sits close to the p50, above it, because most samples are small and a few large ones pull it up. Your numbers will vary, the p99.9 most of all: from 1,000 samples it rests on about one sample.
2. 1 − 0.99¹⁰⁰⁰, which is almost 100%. At 1,000 flows, one flow's p99 is every step's typical case.
3. About twice as slow (the course's run: about 20 s to about 41 s), with thousands of retransmits. `make check` passes; the 3-ping pingmesh is all `ok` or shows one or two misses that look like noise.
4. A few percent loss on some pairs, none on others. Three pings can't see loss of 3 in 100; 300 can.
5. Your answer depends on the ticket's link. Traced from both ends, every lossy pair crosses one spine from one leaf (or arrives at one leaf from it) in at least one direction, leaving one link.
6. The port at one end of that link shows drops. Yes: the path evidence and the counters point at the same link.
7. 360 Gb/s, 90%, with headroom down from 440 to 40 Gb/s. That's tight: a burst or an incast will queue and may drop. The lossy link is slowing every job that crosses it, so draining is still usually right, but do it at a quieter time if you can, or move traffic off gently first, and watch the remaining uplink. Decide your stop condition before you start, for example drops or a rising p99 on that uplink.
8. Yes, with retransmits back near your baseline: tens, not thousands. You gave up half of that leaf's uplink bandwidth. This job's ring doesn't notice; a job that fills both uplinks would.
9. Shutting only the port leaves the spine's end up, so the spine keeps its session until the hold timer (3 minutes) and keeps sending into the dead link. Shutting the neighbor makes both ends withdraw at once.
10. A 300-ping pingmesh with no loss on any pair, then `make grade`. A port that's up can still be lossy; only a loss test shows it's repaired.
