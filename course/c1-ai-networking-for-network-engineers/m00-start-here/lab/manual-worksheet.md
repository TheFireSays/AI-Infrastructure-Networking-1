# Manual worksheet: the course's twelve calculations

Course 1, Module 0. Use this instead of the AI calculator kit, or beside it to check it.

Everything the kit does, you can do with this page and a pocket calculator (your phone's is fine). Every required lab question and the capstone can be finished this way. The kit is a time saver, not a requirement.

Each calculation has the same four parts as the kit: the **formula** in words, the **inputs** to look for, a **worked example**, and a **check** you can do in your head. At the end there's a **practice set with answers**, and a table of **where each lab uses each calculation**. Each lab's own answer key has the numbers for that lab's questions.

## Before any calculation: the five traps

Write each given down as a name, a value and a unit (`S = 1 GB`, `rate = 400 Gb/s`, `N = 8 GPUs`). Then check these five things, because they cause most wrong answers:

1. **Bits and bytes.** Links are in bits per second. Messages, memory and nccl-tests results are in bytes. Divide bits by 8: 400 Gb/s = 50 GB/s.
2. **GB and GiB.** GB is 10⁹ bytes, GiB is 2³⁰, about 7% bigger. Use what the question uses.
3. **Bytes per number.** fp32 is 4, bf16 and fp16 are 2, fp8 is 1, fp4 is half a byte.
4. **One direction or both.** "900 GB/s NVLink" adds both directions: 450 GB/s each way. Work in one direction.
5. **Per GPU, per server or per switch.** Label every number.

## 1. Units and wire time

- **Formula:** time = bytes × 8 ÷ link rate in bits per second. Or, easier: convert the link to GB/s first, then time = GB ÷ GB/s. Fiber adds about 5 ns per meter.
- **Inputs:** size, link rate, cable length if latency matters.
- **Example:** 1 GB at 400 Gb/s. 400 ÷ 8 = 50 GB/s. 1 ÷ 50 = 0.02 s = **20 ms**.
- **Check:** 400G moves 50 GB every second, so 1 GB is a fiftieth of a second.
- **Reference numbers the labs use:** PCIe Gen5 is 32 GT/s per lane with 128b/130b coding, so a lane carries 32 × 128 ÷ 130 ÷ 8 ≈ 3.94 GB/s each way: x16 ≈ **63 GB/s**, x8 ≈ **31.5 GB/s**. Gen4 is half that. An H100 has 3.35 TB/s of memory bandwidth and 989 TFLOP/s of dense bf16 compute.

## 2. Model size in bytes

- **Formula:** bytes = parameters × bytes per number. Gradients are the same size as the weights. Training with Adam in mixed precision keeps about 16 bytes per parameter.
- **Inputs:** parameter count, number format.
- **Example:** 70B in bf16: 70 × 2 = **140 GB** of weights, and 140 GB of gradients each step. Training state: 70 × 16 = **1,120 GB (1.12 TB)**.
- **Check:** for bf16, "billions of parameters × 2" is the answer in GB.

## 3. Traffic per training step

| Parallelism | Bytes each GPU sends per step |
| --- | --- |
| Data parallel (DP), ring all-reduce | 2 × (N − 1) ÷ N × gradient bytes |
| Fully sharded (FSDP) | about 1.5 × the DP number |
| Tensor parallel (TP) | an all-reduce of micro-batch × sequence × hidden × bytes, twice per layer forward and twice backward |
| Pipeline parallel (PP) | one activation (micro-batch × sequence × hidden × bytes) to the next stage per micro-batch, and its gradient back |
| Expert parallel (EP) | tokens × top-k × hidden × bytes each way (out and back), per MoE layer, forward and again backward; (N − 1) ÷ N of it leaves the GPU |

- **Example (DP):** 8B in bf16 on 8 GPUs. Gradients = 16 GB. 2 × 7 ÷ 8 = 1.75. 1.75 × 16 = **28 GB** per GPU. At 50 GB/s: 28 ÷ 50 = **0.56 s (560 ms)**.
- **Check:** 2 × (N − 1) ÷ N is always a bit under 2, so a ring sends about twice the gradient size.

## 4. Collectives and nccl-tests numbers

- **Bytes each GPU sends** for a message of S bytes on N GPUs: all-reduce 2 × (N − 1) ÷ N × S; all-gather, reduce-scatter and all-to-all (N − 1) ÷ N × S.
- **Ring all-reduce time** ≈ 2 × (N − 1) ÷ N × S ÷ link rate, plus 2 × (N − 1) small fixed delays (a few µs each) that only matter for small messages.
- **algbw** = S ÷ time. **busbw** = algbw × 2 × (N − 1) ÷ N for all-reduce, or × (N − 1) ÷ N for the others. Across servers, compare busbw with one server's NICs added together, in GB/s: 50 GB/s for one 400G NIC, 400 GB/s for eight.
- **Example:** all-reduce, 16 servers with one GPU and one 400G NIC each, 1 GB in 50 ms. algbw = 1 ÷ 0.05 = **20 GB/s**. Factor = 2 × 15 ÷ 16 = 1.875. busbw = 20 × 1.875 = **37.5 GB/s**. 37.5 ÷ 50 = **75%** of the link.
- **Fitting alpha and bandwidth from two runs:** time = (steps × alpha) + (factor × size ÷ bandwidth). Run two sizes. Subtract the two times: the alpha part cancels, so bandwidth = factor × (size1 − size2) ÷ (time1 − time2). Put that bandwidth back into either run to get alpha.
- **Check:** busbw shouldn't be above that limit for a ring across servers (in-network reduction, such as NVLS or SHARP, is the exception). Below about 80% of it, something on the path is slow: a fabric link, congestion, or something inside the server, such as PCIe, NUMA placement or a TCP fallback. A ring runs at the speed of its slowest hop.

## 5. Traffic matrix

- **What it is:** a table with one row per sender and one column per receiver. Each cell is the bytes that sender sends that receiver in one step.
- **How:** for each collective, write who sends to whom and how much, then add the cells.
  - Ring all-reduce of S on N GPUs: 2 × (N − 1) ÷ N × S in the cell from each GPU to the next in the ring; 0 elsewhere.
  - All-to-all of S per GPU: S ÷ N in every cell off the diagonal.
  - Pipeline: one activation per micro-batch from each stage to the next.
- **Example:** gpu1 → gpu2 → gpu3 → gpu4 → gpu1 ring, all-reducing 200 MB. Each ring cell = 2 × 3 ÷ 4 × 200 = **300 MB**. Every other cell is 0.
- **Check:** each row adds to what that host sent, and should match the bytes its leaf port received.

## 6. KV cache size and transfer time

- **Formula:** per token = 2 × layers × KV heads × head size × bytes per number. For a prompt, × tokens. Transfer time as in calculation 1.
- **Inputs:** layers, KV heads, head size (hidden ÷ attention heads), number format, prompt length, link rate.
- **Example:** 80 layers, 8 KV heads, head size 128, bf16. 2 × 80 = 160; × 8 = 1,280; × 128 = 163,840; × 2 = **327,680 bytes per token** (320 KiB). 4,096 tokens: 327,680 × 4,096 ≈ **1.34 GB**. At 50 GB/s: **27 ms**.
- **Check:** 70B-class models with grouped KV heads use a few hundred KB per token.

## 7. Oversubscription, bisection and leaf-spine sizing

- **Oversubscription** = downlink capacity ÷ uplink capacity. Worst-case rate per host = host link ÷ ratio.
- **Bisection** (full) = hosts ÷ 2 × link rate.
- **Two tiers at 1:1, k-port switches:** each leaf has k ÷ 2 down and k ÷ 2 up. Most hosts = k × k ÷ 2. Leaves = hosts ÷ (k ÷ 2). Spines = leaves × (k ÷ 2) ÷ k. **Three tiers:** most hosts = k × k × k ÷ 4.
- **Example:** 512 GPUs, 64-port switches. Leaves = 512 ÷ 32 = **16**. Uplinks = 16 × 32 = 512. Spines = 512 ÷ 64 = **8**. **24 switches**, 512 links, **1,024 optics**.
- **Example:** 48 host ports and 16 uplinks at the same speed: 48 ÷ 16 = **3:1**. At 400G, 400 ÷ 3 = **133 Gb/s** per host in the worst case.
- **BGP sessions in a leaf-spine** with one session per link: leaves × spines in all; each leaf runs one per spine.
- **All-to-all across the middle:** with S bytes per GPU on N GPUs split into two halves, each GPU sends about half of S to the other half, so N × S ÷ 4 crosses the middle each way. Full bisection is N ÷ 2 links each way. At R:1 the middle has 1/R of that. Compare the middle's time with the NIC time, (N − 1) ÷ N × S ÷ NIC rate: whichever is longer is the limit. At full bisection the middle takes about half the NIC time, at 2:1 about the same, at 4:1 about twice.
- **Check:** optics = 2 × links, always.

## 8. Frames, encapsulation and MTU

- **On the wire** each frame costs its IP packet + **38 bytes** (Ethernet header 14, FCS 4, preamble 8, gap 12).
- **TCP payload** = MTU − 40 (IP 20 + TCP 20). **Efficiency** = payload ÷ (MTU + 38).
- **Packets per second** on a full link = link rate ÷ ((packet + 38) × 8).
- **Largest ping payload with DF set** = MTU − 20 (IP) − 8 (ICMP).
- **VXLAN adds 50 bytes** over IPv4, 70 over IPv6 (its header is 40 bytes, not 20). Underlay MTU ≥ tenant MTU + 50.
- **Example:** MTU 1500: 1,460 ÷ 1,538 = **94.9%**. MTU 9000: 8,960 ÷ 9,038 = **99.1%**. Tenant 1500 over VXLAN needs underlay **1550**.
- **Check:** jumbo frames save about 4 points of efficiency and many packets.

## 9. ECMP collision odds

- **N flows on M paths all get their own path:** M × (M − 1) × … (N terms) ÷ M^N.
- **Perfectly even split of N flows on 2 paths:** (N choose N ÷ 2) ÷ 2^N.
- **Example:** 2 flows on 2 uplinks: 2 × 1 ÷ 4 = 50% separate, so **50%** share. 4 flows on 4 paths: 4 × 3 × 2 × 1 ÷ 256 = **9.4%** all separate.
- **Check:** a few big flows rarely split evenly; many small ones do.
- **Too long for hand work:** "how often does the busiest of 8 paths carry three or more of 8 flows" needs a count of thousands of layouts. Read it from the lab's answer key (about half the time) and reason from the number.

## 10. Incast, buffers and bandwidth-delay product

- **Incast:** N senders at line rate into one port of the same rate. Peak queue = (N − 1) × bytes each sends. Drain time = peak ÷ port rate. Anything over the buffer is dropped (or paused, on a lossless fabric).
- **BDP** = rate × round-trip time.
- **Example:** 3 senders × 1 MB into a 100G port (12.5 GB/s). Peak = 2 × 1 = **2 MB**. Drain = 2 MB ÷ 12.5 GB/s = **160 µs**. BDP at 400G, 10 µs RTT: 50 GB/s × 0.00001 s = **500 KB**.
- **Check:** with one sender there's no queue at all.

## 11. Tail latency, utilization and latency budgets

- **Slowest of N:** chance at least one of N is slow = 1 − (1 − p)^N. Your phone calculator's `x^y` key does the power.
- **Queue at load ρ:** average packets in the system = ρ ÷ (1 − ρ).
- **Latency budget, one way** ≈ 2 × NIC time + hops × switch latency + one serialization + cables × meters × 5 ns.
- **Percentiles from a list:** sort the list (a spreadsheet's sort is fine). The p-th percentile is the value p% of the way down: of 1,000 samples, p99 is the 990th. Spreadsheets also have `PERCENTILE`, `AVERAGE`, `MIN` and `MAX`. Spreadsheets compute percentiles in slightly different ways, so small differences are normal. A p99.9 from 1,000 samples rests on about one sample, so it moves a lot from run to run; it takes tens of thousands of samples to pin it down.
- **Example:** 1,000 flows, each slow 0.1% of the time: 1 − 0.999^1000 = **63%**. At 90% load: 0.9 ÷ 0.1 = **9** packets.
- **Capacity before a drain:** the links that stay up carry the drained link's traffic. Load on each after = total load on the group ÷ links left. Utilization = that ÷ link speed. Headroom = link speed − load. Above about 80%, bursts start to queue and drop (the queue formula above), so drain at a quieter time, move traffic off gently, or accept the risk and watch the remaining link. Decide before you start what makes you stop: for example, drops or rising p99 on the remaining link.
- **Drain example:** two 400G uplinks at 180 Gb/s each (45%). Drain one: 360 ÷ 1 = **360 Gb/s** on the other, **90%**, and headroom falls from 440 to **40 Gb/s**. That's tight: a burst or an incast will queue.
- **Check:** when N × p is small, 1 − (1 − p)^N ≈ N × p.

## 12. Compute time per step, and what the network can hide

- **Formula:** compute per step ≈ 6 × active parameters × tokens per step. Time = that ÷ (GPUs × peak FLOP/s × utilization). Backward ≈ two thirds of it.
- **Overlap:** once-per-step gradient traffic can hide behind the backward pass if its busiest-link time is shorter. Per-layer traffic (tensor parallel, expert all-to-all) can't hide this way.
- **Why "can", not "does":** gradients are sent in buckets as backward produces them, so the first bucket can't start until backward has made it, and the last bucket is only ready when backward ends. That last bucket's transfer, plus any traffic that didn't fit in backward, shows up as extra step time. Communication also shares the GPU with compute, so backward can run a little slower while it overlaps. Treat "hides" as a first estimate, and check it against a measured step time.
- **Exposed time, first estimate:** exposed ≈ the last bucket's transfer time + max(0, gradient time − backward time). Step ≈ compute + exposed.
- **Example:** 12.9B active, 2,097,152 tokens, 64 GPUs at 989 TFLOP/s and 40%. Top: 6 × 12.9 × 10⁹ × 2,097,152 ≈ 1.62 × 10¹⁷. Bottom: 64 × 989 × 10¹² × 0.4 ≈ 2.53 × 10¹⁶. Time ≈ **6.4 s**, backward ≈ **4.3 s**.
- **Smallest batch that still hides the gradients:** backward time grows with tokens per step, the gradient time doesn't. Work out backward time for one token per GPU, then divide the gradient time by it: that's the smallest number of tokens per GPU that hides it.
- **Overlap example:** backward 4.3 s, busiest-NIC gradient time 0.78 s, sent in 25 equal buckets. Each bucket takes 0.78 ÷ 25 ≈ 0.03 s. 0.78 is well under 4.3, so nearly all of it hides, and only about the last bucket shows: step ≈ 6.4 + 0.03 ≈ **6.43 s**. If the gradient time were 5 s, the exposed part would be about 5 ÷ 25 + (5 − 4.3) = 0.2 + 0.7 = **0.9 s**.
- **Check:** more GPUs shorten it; how the job is split doesn't change it.

## Practice set

Do these by hand, then check below. If you use the kit too, compare its steps with yours.

1. How long does 2 GB take at 200 Gb/s?
2. A 13B model in bf16: how big are the weights, and the training state at 16 bytes per parameter?
3. Data-parallel ring all-reduce of that 13B model on 16 GPUs with 400G NICs: GB per GPU per step, and the time at full rate? Roughly how much with FSDP?
4. nccl-tests all-reduce on 8 servers, each with one GPU and one 200G NIC, moves 512 MB in 50 ms. algbw, busbw, and the percent of the link? Is anything wrong?
5. Four hosts each send 400 MB in an all-to-all. What's in each cell of the traffic matrix, and each row's sum?
6. A model has 32 layers, 8 KV heads and head size 128, in bf16. Bytes per token? An 8,192-token prompt, and its transfer time at 400G?
7. A 32-port 400G leaf has 24 host ports and 8 uplinks. Ratio and worst-case rate per host? For a 256-host two-tier 1:1 fabric of 32-port switches, how many leaves and spines?
8. TCP efficiency at MTU 4200? The underlay MTU for 9,000-byte tenant packets over VXLAN?
9. Three big flows on 4 equal paths: chance each gets its own? Two flows on 4 paths: chance they share?
10. Four senders each send 2 MB into one 100G port with 4 MB of buffer. Peak queue, drain time, and how much doesn't fit? BDP at 100G with a 20 µs RTT?
11. 500 flows each slow 0.2% of the time: chance a step has at least one slow flow? Average packets queued at 80% load? A leaf has four 400G uplinks at 200 Gb/s each: after draining one, what does each remaining uplink carry, at what utilization?
12. An 8B dense model, 1,048,576 tokens per step, 32 GPUs at 989 TFLOP/s and 40%: compute time per step, and backward?

### Answers

1. 200 ÷ 8 = 25 GB/s; 2 ÷ 25 = **80 ms**.
2. 13 × 2 = **26 GB**; 13 × 16 = **208 GB**.
3. 2 × 15 ÷ 16 × 26 = **48.75 GB**; ÷ 50 GB/s = **0.975 s**. FSDP ≈ 1.5 × 48.75 ≈ **73 GB**.
4. algbw = 0.512 ÷ 0.05 = **10.24 GB/s**; busbw = 10.24 × 1.75 = **17.92 GB/s**; 17.92 ÷ 25 = **72%**. Under 80%: look for a slow link or congestion.
5. Each off-diagonal cell **100 MB** (400 ÷ 4); each row sums to **300 MB**.
6. 2 × 32 × 8 × 128 × 2 = **131,072 bytes (128 KiB)**; × 8,192 ≈ **1.07 GB**; ÷ 50 GB/s ≈ **21.5 ms**.
7. 24 ÷ 8 = **3:1**, **133 Gb/s**. Leaves = 256 ÷ 16 = **16**; spines = 16 × 16 ÷ 32 = **8**.
8. 4,160 ÷ 4,238 = **98.2%**. 9,000 + 50 = **9,050** at least.
9. 4 × 3 × 2 ÷ 64 = **37.5%**. Separate = 4 × 3 ÷ 16 = 75%, so they share **25%**.
10. Peak = 3 × 2 = **6 MB**; drain = 6 MB ÷ 12.5 GB/s = **480 µs**; **2 MB** doesn't fit (dropped, or paused if lossless). BDP = 12.5 GB/s × 0.00002 s = **250 KB**.
11. 1 − 0.998^500 ≈ **63%** (N × p = 1, too big for the shortcut). 0.8 ÷ 0.2 = **4** packets. Drain: 4 × 200 = 800 Gb/s over 3 links ≈ **267 Gb/s** each, **67%**: fine to drain.
12. 6 × 8 × 10⁹ × 1,048,576 ≈ 5.03 × 10¹⁶; ÷ (32 × 989 × 10¹² × 0.4 ≈ 1.27 × 10¹⁶) ≈ **4.0 s**; backward ≈ **2.65 s**.

## Where each lab uses each calculation

| Lab | Calculations |
| --- | --- |
| Lab 0 (kit check) | 1 |
| Lab 1 (GPU endpoint) | 1, 2 |
| Lab 2 (training traffic) | 3, 4, 5, 12 |
| Lab 3 (collectives and nccl-tests) | 4, 5, 7 |
| Lab 4 (inference traffic) | 1, 3, 6, 10 |
| Lab 5 (topologies and sizing) | 7, 8 |
| Lab 6 (BGP underlay and ECMP) | 7, 9 |
| Lab 7 (MTU, PMTUD, BFD) | 1, 8 |
| Lab 8 (EVPN-VXLAN) | 8 |
| Lab 9 (ECMP and elephants) | 4, 9 |
| Lab 10 (incast and buffers) | 1, 10 |
| Lab 11 (tail latency) | 11 |
| Lab 12, capstone part 1 | 2, 3, 4, 7, 9, 12 |

Where a lab says "ask the kit", do the same question with the calculation listed here, and compare with that lab's answer key. For lab 11's percentiles, a spreadsheet does the sorting.
