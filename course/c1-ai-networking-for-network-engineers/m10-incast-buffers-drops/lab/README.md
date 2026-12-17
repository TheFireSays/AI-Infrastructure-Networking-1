# Lab 10: Incast, buffers and drops

**Time:** about 1 hour. **Needs:** your lab codespace with the finished fabric (`make up`), and your AI calculator kit or the [manual worksheet](../../m00-start-here/lab/manual-worksheet.md).

This lab wraps [Lab 10A, Incast and buffers](../../../../labs/08-incast/README.md) from the fabric. Follow its steps; this page adds the module's questions and the answer key.

> **What this lab can and can't show.** The queue you shrink is a Linux netem queue on the switch's port, set from the codespace, and the senders run TCP. That teaches incast, queueing delay, tail drop and where to find the evidence. It isn't evidence of a switch chip's shared buffer or its thresholds, and SONiC-VS doesn't send real PFC pauses or mark ECN when a queue fills. Real congestion-triggered PFC and ECN, DCQCN and how badly RoCE reacts to a drop need hardware. Section 10.5 maps those pieces, and Course 2 goes further.

## What

You'll build an incast of three senders into gpu3, shrink the port's queue until it overflows, find the drops in the switch counters and the retransmits at the senders, and work out with the manual worksheet (calculation 10) how much buffer it would take not to drop.

## Why

Incast is the other common "the network is slow" ticket, and unlike a hash collision it drops packets. Knowing where to look, and what the numbers mean, is what lets you say whether the fix is buffer, transport or placement.

## How

### Part 1: Predict

With the manual worksheet (calculations 1 and 10), before you start:

1. Three senders, 50 MB each, into gpu3's 200 Mbit/s link. How long must the incast take, at best?
2. Three senders each burst 2 MB at once into one 200 Mbit/s port, and each sender's own link is 200 Mbit/s. What's the peak queue? How long does the last byte wait?

### Part 2: The incast with a big queue

Do Lab 10A part 1. Then:

3. Which port sent the most packets? Were there any drops or retransmits?
4. The port's queue holds 10,000 packets. Why does a big queue hide the incast, and what did every packet pay instead?

### Part 3: A small queue

Do Lab 10A part 2. Then:

5. Which port shows drops? Which senders show retransmits? Write down the numbers.
6. Why did the incast still take about 6 seconds?
7. If these were RoCE flows using go-back-N, would you expect about 6 seconds? Why not?

### Part 4: How much buffer?

Do Lab 10A part 3. Then:

8. 63 senders each burst 1 MB into one 400 Gb/s port. What peak queue? How long to drain it?
9. Name two ways to stop this incast dropping without a bigger buffer, and what each does to the senders.

Do Lab 10A part 4 to put the fabric back.

## Answer key

1. About 6 seconds. 150 MB is 1,200 Mbit, and 1,200 ÷ 200 = 6.
2. 4 MB: (3 − 1) × 2 MB. It drains at 200 Mbit/s, which is 25 MB/s, so 4 ÷ 25 = 0.16 s: the last byte waits about 160 ms.
3. `leaf2 Ethernet8`, the port down to gpu3. No drops, and retransmits about 0.
4. The queue held the whole burst, so nothing dropped. Every packet waited in line, so the cost was delay instead of loss.
5. `leaf2 Ethernet8` only. All three senders show a few retransmits (the course's run saw 7, 11 and 14).
6. TCP fast-retransmitted within a round trip, and the port never went idle, so the total time was still set by the port's rate.
7. No. Each loss would make the sender resend everything after the lost packet, so the port would carry the same bytes more than once and the incast would take longer, often much longer.
8. 62 MB: (63 − 1) × 1 MB. At 400 Gb/s (50 GB/s) that drains in 62 ÷ 50,000 s, about 1.24 ms.
9. ECN: the switch marks packets before the queue fills and the senders slow down. PFC: the switch pauses the upstream port so nothing more arrives. A third, outside the network: spread the senders in time or across receivers, through the collective's algorithm or the job's placement.
