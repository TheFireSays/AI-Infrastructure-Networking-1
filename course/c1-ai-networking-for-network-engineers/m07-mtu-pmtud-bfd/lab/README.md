# Lab 7: MTU, BFD and a gray link

**Time:** about 2 hours. **Needs:** your lab codespace with the finished fabric (`make up`), and your AI calculator kit or the [by-hand worksheet](../../m00-start-here/lab/by-hand-worksheet.md).

This lab wraps two labs from the fabric: [Lab 7A, MTU](../../../../labs/02-mtu/README.md) and [Lab 7B, BFD](../../../../labs/03-bfd/README.md). Follow their steps on the switches; this page adds the module's questions, a gray-link part, and the answer key.

## What

You'll measure the fabric's MTU, break it two ways, find the break the way an operator does, then turn on BFD and see what it catches and what it doesn't.

## Why

An MTU mismatch and a lossy link are two of the most common reasons a job runs slow on a fabric that "looks fine". You'll see both here before module 11 hunts one down.

## How

### Part 1: Measure, with the kit first

Before you touch the fabric, use the kit:

1. Frame efficiency for TCP at an MTU of 1,500 and of 9,000 (38 bytes of Ethernet overhead on the wire, 40 of IP and TCP).
2. Packets a second on a 400 Gb/s link full of 1,500-byte and of 9,000-byte packets.
3. **By hand:** the largest ping payload that fits a 9,000-byte MTU with DF set.

Then do Lab 7A part 1 and check answer 3 on the fabric.

### Part 2: Break the MTU two ways

Do Lab 7A parts 2 to 4. Then:

4. In part 2 the host got an ICMP message and in part 3 it didn't. In one sentence each, why?
5. In part 3, write the symptom a user would report, the way module 11's tickets do.
6. With the kit: an underlay carries VXLAN (50 bytes of overhead) and the hosts send 9,000-byte packets. What's the smallest switch MTU that works? Does 9,100 work?

### Part 3: BFD

Do Lab 7B parts 1 to 4. Then:

7. Without BFD, how long would leaf1 have kept the dead path in its route? Where does that number come from?
8. With BFD on, time it yourself: run `vtysh -c 'show bfd peers brief'` on leaf1 right after you break the link. Was it already down?

### Part 4: A gray link

Leave BFD on from Lab 7B. (If your codespace stopped since then, the fabric didn't survive the stop. Run `make restore` if you ran `make save` with BFD on, then `make check`. Otherwise run `make up` and `make check`, then turn BFD on again with Lab 7B Part 2.) Make one link lose 3% of packets, both ways:

<!-- on: codespace shell -->
```
make links LOSS=3 LINK=spine2-leaf1
make check
make pingmesh
make pingmesh COUNT=300
```

<!-- on: leaf1 shell -->
```
vtysh -c 'show bfd peers brief'
```

9. What do `make check`, the 3-ping pingmesh and BFD say? What does the 300-ping pingmesh say?
10. Which pairs lost packets, and what do they have in common?

Put it back, and reset the fabric so later labs start without BFD:

<!-- on: codespace shell -->
```
make links LOSS=0 LINK=spine2-leaf1
make reset
```

## Answer key

1. About 94.9% at 1,500 (1,460 of 1,538 bytes on the wire) and 99.1% at 9,000 (8,960 of 9,038).
2. About 32.5 million at 1,500 (400 × 10⁹ ÷ (1,538 × 8)) and 5.5 million at 9,000.
3. 8,972 bytes: 9,000 minus 20 of IP and 8 of ICMP.
4. Part 2: a router was asked to forward a packet bigger than its outgoing port, so it sent "fragmentation needed" back. Part 3: the sending end's own port allowed the frame and the receiving end dropped it, so no router was involved and nothing came back.
5. Something like: "Big transfers between some GPU pairs stall. Ping works. Nothing is down."
6. 9,050: 9,000 plus 50. Yes, 9,100 works, with 50 bytes to spare. A fabric whose switch ports were exactly 9,000 would black-hole every full-size overlay packet.
7. Up to 180 seconds, FRR's default BGP hold time, because the port stayed up and only missed keepalives would have told BGP.
8. Almost certainly yes: 300 ms × 3 is about 0.9 seconds, faster than you can type the command.
9. `make check` passes, the 3-ping pingmesh is all `ok` or shows one miss, and BFD stays `up`. The 300-ping pingmesh shows a few percent lost on some pairs and 0% on others. A clean short run doesn't mean BFD is stable: at 3% loss, three hellos in a row go missing about 1 time in 37,000. With 300 ms hellos that's 288,000 a day, so a simple model gives about 7 or 8 runs of three misses per direction per day. You'd see the occasional BFD flap, which looks like a different problem, rather than a steady signal that the link is lossy.
10. The pairs that lost packets are ones whose traffic hashes through leaf1 and spine2 in at least one direction. Pairs on the same leaf never touch it. That pattern is how module 11 finds the link.
