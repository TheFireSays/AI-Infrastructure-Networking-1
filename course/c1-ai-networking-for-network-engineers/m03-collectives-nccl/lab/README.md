# Lab 3: Collectives on the wire

**Time:** about 2 hours, plus 20 minutes for the optional part 8. **Needs:** your lab codespace with the fabric up (parts 2, 3, 4 and 8), your AI calculator kit or the [manual worksheet](../../m00-start-here/lab/manual-worksheet.md) (parts 1, 5 and 6), and a browser for the saved NCCL files (parts 6 and 7).

There's no code to write. You run a real ring all-reduce between the fabric's four hosts, break one link and watch the whole ring slow down, then read the two kinds of NCCL output a GPU team will hand you when they say "the network is slow". The answer key is at the end.

> **What this lab can and can't show.** The ring here is iperf3 flows between four containers, on links slowed with Linux netem in the codespace. It does show the bytes each step sends, the waiting, one slow hop setting the speed of the whole ring, and two flows colliding on an uplink. It isn't evidence of NCCL's own behavior, GPU or NVLink speed, RDMA and GPUDirect, or the busbw a real cluster reaches. For GPU-scale numbers, use the simulated files in Parts 6 and 7 and the published 64-GPU result in section 3.5.

## What

A collective is one call in the program and dozens of messages on the wire. You'll do a ring all-reduce by hand, run one on the fabric round by round, work out its bus bandwidth and compare it with the links, and see that one slow link sets the speed of the whole ring. Then you'll read an nccl-tests table and three NCCL start-up logs for the faults that matter to a network engineer.

## Why

When a training job is slow, the GPU team often brings two things: an nccl-tests run with a busbw number that's lower than they hoped, and an `NCCL_DEBUG=INFO` log. If you can read both, you can tell in minutes whether the problem is a slow link, a NIC that isn't being used, or a server that isn't using RDMA at all. If you can't, the conversation goes in circles.

## How

### Part 1: The ring on paper

Four GPUs each hold a vector cut into four chunks, A to D:

| GPU | A | B | C | D |
| --- | --- | --- | --- | --- |
| gpu1 | 10 | 20 | 30 | 40 |
| gpu2 | 1 | 2 | 3 | 4 |
| gpu3 | 100 | 200 | 300 | 400 |
| gpu4 | 5 | 6 | 7 | 8 |

The ring is gpu1 → gpu2 → gpu3 → gpu4 → gpu1. In reduce-scatter step 1, each GPU sends one chunk to the next, which adds it to its own copy: gpu1 sends A, gpu2 sends B, gpu3 sends C and gpu4 sends D. In each later step, every GPU passes on the chunk it has just added to.

1. After step 1, what does gpu2 hold in chunk A? What does gpu1 hold in chunk D?
2. After all three reduce-scatter steps, which finished chunk does each GPU own, and what are the four finished values?
3. How many steps does the whole all-reduce take, and how many chunks does each GPU send?
4. The vector is 200 MB. How many MB does each GPU send in all? Check it against 2(N − 1)/N × S.

Then ask your kit:

```text
Ring all-reduce of 64 MB on 16 GPUs, 400G links, alpha 5 µs. How long, and how much of that is alpha?
```

5. Check the bandwidth part of the kit's answer **by hand**.

### Part 2: Run a ring all-reduce

Start the fabric if it isn't running, give every link the lab speed of 200 Mbit/s, and clear the counters:

<!-- on: codespace shell -->
```bash
make up
make check
make links SPEED=200M
make counters-clear
```

Now run a 200 MB ring all-reduce. `make allreduce` sends real data round the ring gpu1 → gpu2 → gpu3 → gpu4 → gpu1: three reduce-scatter rounds and three all-gather rounds, each one every host sending a 50 MB chunk to the next.

<!-- on: codespace shell -->
```bash
make allreduce SIZE=200M
make counters
```

It takes about half a minute. Answer:

6. What was the total time? Work out algbw (size ÷ time) and busbw (algbw × 2(N − 1)/N) **by hand**, in Mbit/s, and check them against the printout.
7. Compare busbw with the 200 Mbit/s links. What fraction of the link did the ring get?
8. How long would 300 MB per host take at the full 200 Mbit/s? Give two reasons your run took longer. Look at each round's time next to its slowest hop.
9. In `make counters`, find each host's port on its leaf. About how many packets did each host send? Check with 300 MB ÷ about 8,900 bytes per packet.
10. Which two hops of the ring cross the spines? Which leaf ports would you expect to be the busiest?

### Part 3: One slow link

Slow one host's link to a quarter of the others and run the same all-reduce:

<!-- on: codespace shell -->
```bash
make links SPEED=50M LINK=leaf2-gpu3
make allreduce SIZE=200M
```

11. Before you look: one link in four is a quarter of the speed. Predict the new total time.
12. What did you get? Which hops does the printout name as the slowest, and why two of them?
13. Three of the four links are still at 200 Mbit/s. Why does the whole ring slow down, not just a quarter of it?
14. What would a GPU team see in their busbw if one server's NIC trained at a quarter of its speed?

Put the link back before you go on:

<!-- on: codespace shell -->
```bash
make links SPEED=200M
```

### Part 4: Ring order

The ring order is up to the library. Run the same all-reduce with the hosts in a different order:

<!-- on: codespace shell -->
```bash
make counters-clear
make allreduce SIZE=200M RING="gpu1 gpu3 gpu2 gpu4"
make counters
```

15. List the four hops of this ring. How many cross the spines now, against two in Part 2?
16. How many MB crossed the spines in Part 2, and how many now?
17. Each leaf now sends two flows up at once. When can that make the ring slower, and how would `make counters` show it?

### Part 5: All-to-all against the bisection

Ask your kit:

```text
An all-to-all of 64 MB per GPU on 16 GPUs with 400G NICs. How many bytes cross the middle of the fabric each way, and how long does it take at full bisection, at 2:1 and at 4:1 oversubscription? What's the limit set by the GPUs' own NICs?
```

18. At which ratio does the fabric's middle, not the NICs, become the limit?
19. In Lab 2 Part 3 you ran an all-to-all on four hosts. What share of its flows crossed the spines? Why does a ring all-reduce barely notice an oversubscribed core while an all-to-all fills it?

### Part 6: Read an nccl-tests table

Open [`data/all_reduce_perf-16.txt`](data/all_reduce_perf-16.txt). It's simulated nccl-tests output, in the real tool's format but not run on GPUs, for 16 H100s on 16 servers, one GPU and one 400G NIC per server. With one NIC per server, one NIC is the limit to compare with. Read the out-of-place columns.

20. Work out the busbw factor for 16 ranks. Check the 268,435,456-byte row **by hand**: algbw from size and time, then busbw.
21. What is the peak busbw? What percentage of a 400G NIC is it? If the same 16 GPUs sat in two servers with eight 400G NICs each, what peak would you expect from a healthy fabric?
22. From 8 bytes to 256 KB the time hardly changes. What's it made of, and roughly how big is it?
23. At what size does busbw first reach half its peak, and 80% of it?
24. The last line says "Avg bus bandwidth: 21.83". Why is that a poor number to compare with the NIC?

Paste a few rows into your kit and ask it to recompute algbw and busbw, as a check on your own work.

### Part 7: Annotate three NCCL logs

[`data/nccl-16-healthy.log`](data/nccl-16-healthy.log), [`data/nccl-16-suspect.log`](data/nccl-16-suspect.log) and [`data/nccl-16-socket.log`](data/nccl-16-socket.log) are simulated `NCCL_DEBUG=INFO` start-up logs from one two-server, 16-GPU job with eight GPUs and eight NICs per server, unlike Part 6's table. All three follow the NCCL 2.2x log format, but none was captured from real GPUs. Open each one in your browser and use the find box (Ctrl+F, or Cmd+F on a Mac) to count matches.

Start with the healthy log:

25. Find `Using network`. What does it say? Find `NET/IB : Using`: how many NICs does NCCL list?
26. Find the line `Channel 00/16`. Which rank leaves the first server, to which rank, and which rank comes back? Do the same for `Channel 01/16`.
27. Count `GDRDMA`, then `via NET/IB/0`, `via NET/IB/3` and `via NET/IB/7`. What pattern do you see?

Now the other two logs. For each, find what's different from the healthy one:

28. **Suspect log:** count `GDRDMA`, then `via NET/IB/N` for each N from 0 to 7. Find `WARN`. Name the three problems, and say which one is yours to chase as the network engineer.
29. **Socket log:** what does `Using network` say now, and which interface carries the traffic between servers? Why is that worse than slow?

### Part 8 (optional): Find alpha and beta on your fabric

For deeper dive 3.7. Run the all-reduce at two sizes, with every link at 200 Mbit/s:

<!-- on: codespace shell -->
```bash
make allreduce SIZE=200M
make allreduce SIZE=40M
```

Then ask your kit:

```text
A 4-rank ring all-reduce took T1 seconds at 200 MB and T2 seconds at 40 MB. Fit time = 6 × alpha + 1.5 × size ÷ bandwidth and give alpha and the bandwidth in Mbit/s.
```

30. What alpha and bandwidth did you get? Check alpha against Part 2: each round's time minus its slowest hop.
31. Your alpha is a large part of a second; a real NIC's is a few microseconds. Where does the fabric's come from, and what does the size of a message have to be before alpha stops mattering?

## Check yourself

- [ ] You can fill in a four-GPU ring all-reduce by hand and say how many bytes each GPU sends.
- [ ] You worked out algbw and busbw from a size and a time, and compared busbw with the link.
- [ ] You saw one slow link slow down the whole ring, and can say why.
- [ ] You can find the peak, the floor and the 80% size in an nccl-tests table.
- [ ] You can spot lost GPUDirect, an unused NIC and a socket fallback in an NCCL log.

## Answer key

The fabric numbers below come from one test run of these commands on a GitHub codespace-sized runner. Yours will differ by tens of percent; the shapes won't. Part 4 and Part 8 weren't part of that test run, so their answers are what to expect, not what we measured.

**Part 1**

1. gpu2's A is 10 + 1 = **11**. gpu1's D is 40 + 8 = **48** (gpu4 sent its D to gpu1).
2. gpu1 owns **B = 228**, gpu2 owns **C = 340**, gpu3 owns **D = 452**, gpu4 owns **A = 116**. Each finished chunk is the sum of that column.
3. **Six steps**, 2(N − 1); each GPU sends **six chunks**, three in each half.
4. Six chunks of 50 MB = **300 MB**. 2 × 3 ÷ 4 × 200 MB = 300 MB.
5. 2 × 15 ÷ 16 × 64 MB = 120 MB per GPU, ÷ 50 GB/s = **2.4 ms**. Alpha adds 30 × 5 µs = 0.15 ms, so about **2.55 ms** in all.

**Part 2**

6. Our runs took **20 to 24 s**. At 20.1 s: algbw = 200 MB ÷ 20.1 s = 10.0 MB/s = **80 Mbit/s**. busbw = 10.0 × 1.5 = 14.9 MB/s = **119 Mbit/s**. Check your own run the same way.
7. About **half to 60%** of 200 Mbit/s.
8. 300 MB × 8 ÷ 200 Mbit/s = **12 s**. Two reasons: each hop ran at about 140 to 180 Mbit/s, not 200, because TCP through a shaped link never quite fills it; and each round took about 0.5 to 0.9 s longer than its slowest hop, the time to start the round's connections. That second one is the lab's alpha.
9. About **34,000** packets sent by each host (RX on its leaf port). 300 MB ÷ 8,900 bytes ≈ 33,700.
10. **gpu2 → gpu3** and **gpu4 → gpu1**. The leaves' uplinks carry those two hops; the host ports all carry the same amount. The four leaf-to-spine ports show traffic only where ECMP put those two flows.

**Part 3**

11. Each 50 MB chunk over 50 Mbit/s takes 8 s, and every round has one, so about 6 × (8 + 1) ≈ **54 s**.
12. Our runs: **63 to 65 s**, busbw about **37 Mbit/s**. The slowest hop was **gpu2 → gpu3** or **gpu3 → gpu4** in every round: the shaped link carries gpu3's traffic in both directions, in and out.
13. Every round ends only when every hop has finished, so every round waits for the slow link. The other three links spend most of each round idle. **A ring runs at the speed of its slowest hop.**
14. busbw would drop to about a quarter of the NIC, on every size above a few MB, though only one server has the fault. Ask which servers are in the job and look for the one link that trained low.

**Part 4**

15. gpu1 → gpu3, gpu3 → gpu2, gpu2 → gpu4, gpu4 → gpu1. **All four** cross the spines.
16. Part 2: 2 hops × 6 rounds × 50 MB = **600 MB**. Now: 4 × 6 × 50 = **1,200 MB**, twice as much.
17. Each leaf sends gpu1 → gpu3 and gpu2 → gpu4 up at the same time. With two uplinks, ECMP's hash may put them on different spines (no change in time) or on the same one (that uplink is shared, each flow gets half, and every round is about twice as long). `make counters` shows it: both flows' packets on one leaf uplink and almost none on the other. A good library picks the order with the fewest crossings; this is why.

**Part 5**

18. Half of the 16 × 64 MB crosses the middle: **256 MB each way**. Full bisection (8 × 50 GB/s = 400 GB/s): **0.64 ms**. 2:1: **1.28 ms**. 4:1: **2.56 ms**. The NICs' own limit: each GPU sends 15/16 × 64 MB, about 60 MB, in about **1.2 ms**. At **2:1** the middle and the NICs are about even; at **4:1** the middle is the limit, twice as slow as the GPUs could go.
19. **8 of 12** flows, two-thirds of the bytes. A ring all-reduce only talks to neighbors, so a good ring order puts few hops across the core; an all-to-all sends from every GPU to every other, so half its bytes must cross the middle whatever the order.

**Part 6**

20. 2 × 15 ÷ 16 = **1.875**. 268,435,456 B ÷ 10,707.34 µs = **25.07 GB/s** algbw; × 1.875 = **47.0 GB/s** busbw.
21. About **47 GB/s**, **94%** of 50 GB/s. A healthy fabric. On two servers with eight 400G NICs each, the limit is the server's eight NICs together, **400 GB/s**, so expect a peak of about **350 GB/s or more**. A peak of 47 there would be a badly broken fabric. Section 3.5 shows a published 64-GPU example that peaks at 379 GB/s.
22. About **27.5 µs**, almost all fixed cost: software, NIC, switches and the steps of the algorithm. At these sizes the data takes nanoseconds. That's alpha.
23. Half the peak, about 23.5 GB/s: first at **524,288 bytes**, 512 KiB (26.45). 80%, about 37.6 GB/s: first at **2 MB** (38.61).
24. It averages every row, and half the rows are tiny messages that never get near the link. Compare the **peak** busbw, at the large sizes, with the NIC.

**Part 7**

25. `Using network IB`: RDMA. **Eight** NICs, mlx5_0 to mlx5_7, all RoCE.
26. Channel 00: rank **0 → 8** leaves the first server and rank **9 → 1** comes back. Channel 01: **1 → 9** out, **10 → 2** back. Each channel shifts the ring by one GPU, so each crossing lands on a different NIC.
27. **64** `GDRDMA` matches, and **8** for each NIC: every connection uses GPUDirect RDMA, and all eight NICs carry an equal share.
28. **0** `GDRDMA`: GPUDirect RDMA is lost, so every byte goes through host memory. **32** on `NET/IB/0`, **32** on `NET/IB/1`, **0** on the others: two NICs carry everything, a quarter of the bandwidth. `WARN NET/IB : mlx5_5:1 Got async event : port error` on node-b: a port problem. The port error is **yours**: check that switch port, its optics and its error counters. The other two usually start on the server: the GPUDirect driver and how NCCL sees the GPU and NIC layout. Raise them with the GPU team.
29. `Using network Socket`, and `NET/Socket : Using [0]eth0`: all traffic between servers goes over **TCP on eth0**, the management interface. That isn't a slow fabric, it's no fabric: the job never touches the RDMA NICs. Look for missing RDMA drivers or a setting such as `NCCL_IB_DISABLE`.

**Part 8**

30. Expect alpha between about **0.5 and 1 s** and bandwidth between about **140 and 160 Mbit/s**. One of our runs took 19.75 s at 200 MB and 6.87 s at 40 MB, which fits alpha ≈ **0.6 s** and about **150 Mbit/s**. Check it against your Part 2 printout: each round was about that much longer than its slowest hop.
31. Each round starts new TCP connections between containers, and each one ramps up from slow start. A message spends half its time on alpha when size = alpha × bandwidth: 0.6 s × 150 Mbit/s ≈ **11 MB**, and up to about 17 MB if your alpha was nearer 1 s. Below that, a faster link wouldn't help this fabric. On a real fabric the same sum gives a few hundred KB.
