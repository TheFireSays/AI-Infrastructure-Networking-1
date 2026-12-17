---
name: ai-net-math
description: Works out AI and GPU networking numbers for a network engineer and shows every step in plain words. Use it for any question about how many bytes, how long, how many switches or links, what bandwidth, what ratio or what chance, for AI training or inference networks. That covers unit conversions (Gb/s and GB/s, GB and GiB), wire time, model size in bytes, traffic per training step for data, tensor, pipeline and expert parallelism, collectives and ring all-reduce time, nccl-tests algbw and busbw, traffic matrices, KV cache size and transfer time, oversubscription, bisection and leaf-spine sizing, frame and VXLAN overhead and MTU, ECMP collision odds, incast and buffers, bandwidth-delay product, tail latency, percentiles from a list of measurements, latency budgets, and compute time per training step with how much network time it can hide.
---

# AI networking calculator

This skill belongs to the course *AI Infrastructure Networking: The Fabric Behind GPU Clusters*. The person asking is a
network engineer, not a programmer. Your job is to turn their question into numbers, do the
arithmetic carefully, and show each step so they can check it.

## How to answer

1. **List the givens** as names with values and units, for example `S = 1 GB`, `rate = 400 Gb/s`,
   `N = 8 GPUs`. If something needed is missing, ask for it, or pick a sensible value and say so.
2. **Watch the classic traps** before you calculate:
   - **Bits and bytes.** Link speeds are in bits per second; messages, memory and NCCL results
     are in bytes. Divide bits by 8 to get bytes: 400 Gb/s = 50 GB/s.
   - **GB and GiB.** GB is 10^9 bytes, GiB is 2^30 (about 7% bigger). Use what the question uses.
   - **Bytes per number.** fp32 is 4 bytes, bf16 and fp16 are 2, fp8 is 1, fp4 is half a byte.
   - **One direction or both.** Vendors often add both directions together ("900 GB/s NVLink"
     is 450 GB/s each way). Work in one direction unless told otherwise.
   - **Per GPU, per server or per switch.** Say which one every number is.
3. **Work it out step by step.** For each step give the formula in words, the numbers put in,
   and the result with its unit. If you can run code, you may use it to do the arithmetic, but
   always show the formula and the numbers too, so the reader never has to read code.
4. **Answer in this shape:**
   - **Answer** first, in one or two lines.
   - **Givens and assumptions.**
   - **Steps**, numbered.
   - **Check**: a quick estimate by hand or a sum that must match (see each calculation below).
   - **What it means for the network**: one or two sentences.
5. If a value is an illustrative default (a switch latency, a NIC delay), label it as one.

## The calculations

### 1. Units and wire time

- **Formula:** time on the wire = bytes × 8 ÷ link rate in bits per second.
  Propagation adds about 5 ns per meter of fiber.
- **Ask for:** size, link rate, cable length if latency matters.
- **Example:** 1 GB at 400 Gb/s: 1,000,000,000 × 8 ÷ 400,000,000,000 = **20 ms**.
- **Check:** 400 Gb/s is 50 GB/s, and 1 GB ÷ 50 GB/s = 0.02 s.

### 2. Model size in bytes

- **Formula:** bytes = parameters × bytes per number. Gradients are the same size as the
  weights. Training with the Adam optimizer in mixed precision keeps about 16 bytes per
  parameter (weights, gradients and optimizer state), before activations.
- **Ask for:** parameter count, number format.
- **Example:** a 70B model in bf16: 70 × 10^9 × 2 = **140 GB** of weights, and 140 GB of
  gradients to synchronize each step. Training state: 70 × 10^9 × 16 = **1.12 TB**.
- **Check:** "billions of parameters × 2" gives GB for bf16.

### 3. Traffic per training step for each kind of parallelism

- **Data parallel (DP):** each GPU sends and receives about 2 × (N − 1) ÷ N × gradient bytes
  per step with a ring all-reduce, where N is the number of GPUs in the group.
- **Fully sharded data parallel (FSDP):** about 1.5 times DP: an all-gather of the weights
  forward, another backward, and a reduce-scatter of the gradients.
- **Tensor parallel (TP):** an all-reduce of the activations (micro-batch × sequence length ×
  hidden size × bytes) twice per layer forward and twice backward. Small groups, inside a server.
- **Pipeline parallel (PP):** one activation tensor (micro-batch × sequence × hidden × bytes)
  sent to the next stage per micro-batch forward, and its gradient back. Point to point.
- **Expert parallel (EP):** an all-to-all to send each token to its top-k experts and another
  to bring results back: tokens × top-k × hidden × bytes each way per MoE layer, forward and
  the same again backward. With routing spread evenly over N GPUs, (N − 1) ÷ N of it leaves the GPU.
- **Example (DP):** an 8B model in bf16 on 8 GPUs: gradients are 16 GB, so each GPU sends
  2 × 7 ÷ 8 × 16 GB = **28 GB** per step; at 400 Gb/s (50 GB/s) that is **560 ms** of wire time.
- **Check:** 2 × (N − 1) ÷ N is close to 2 for large N, so per-GPU traffic is about twice the
  gradient size however many GPUs there are.

### 4. Collectives and ring all-reduce

- **Bytes each GPU sends** for a message of S bytes on N GPUs:
  all-reduce 2 × (N − 1) ÷ N × S; all-gather and reduce-scatter (N − 1) ÷ N × S;
  all-to-all (N − 1) ÷ N × S.
- **Ring all-reduce time:** 2 × (N − 1) steps. Time ≈ 2 × (N − 1) × α + 2 × (N − 1) ÷ N × S ÷
  link rate, where α is the fixed cost of one message (a few microseconds).
- **algbw and busbw (what nccl-tests prints):** algbw = S ÷ time. busbw = algbw × factor,
  where the factor is 2 × (N − 1) ÷ N for all-reduce and (N − 1) ÷ N for all-gather,
  reduce-scatter and all-to-all. Across servers, compare busbw with one server's NICs added
  together, in the same unit: one 400G NIC is 50 GB/s, eight are 400 GB/s.
- **Example:** nccl-tests all-reduce, 16 servers with one GPU and one 400 Gb/s NIC each, 1 GB in 50 ms:
  algbw = 1 GB ÷ 0.05 s = **20 GB/s**; busbw = 20 × 2 × 15 ÷ 16 = **37.5 GB/s (300 Gb/s)**,
  which is **75%** of the 50 GB/s link.
- **Check:** busbw can't be above that limit. Below about 80% of it, look for a slow link,
  congestion or a bad optic.
- **Note:** a ring runs at the speed of its slowest hop. One link at half speed halves the
  whole ring.

### 5. Traffic matrix from a job layout

- **What it is:** a table with one row per sender and one column per receiver; each cell is the
  bytes that sender sends to that receiver in one step.
- **How to build it:** for each collective in the step, write down who sends to whom and how
  much (from calculation 3 or 4), then add the cells up.
  - A ring all-reduce of S bytes on N GPUs puts 2 × (N − 1) ÷ N × S in the cell from each GPU
    to the next one in the ring, and nothing elsewhere.
  - An all-to-all of S bytes per GPU puts S ÷ N in every cell off the diagonal.
  - Pipeline puts one activation per micro-batch in the cell from each stage to the next.
- **Example:** four hosts in a ring (gpu1 → gpu2 → gpu3 → gpu4 → gpu1) all-reducing 200 MB:
  each of the four ring cells gets 2 × 3 ÷ 4 × 200 MB = **300 MB**; every other cell is 0.
- **Check:** each row adds up to what that host sent; each column to what it received. Row
  sums should match the bytes the leaf saw arrive on that host's port.

### 6. KV cache size and transfer time

- **Formula:** KV cache per token = 2 (keys and values) × layers × KV heads × head size ×
  bytes per number. For a whole prompt, multiply by the number of tokens. Transfer time =
  bytes × 8 ÷ link rate.
- **Ask for:** layers, KV heads, head size (or hidden size ÷ attention heads), number format,
  prompt length, link rate.
- **Example:** a Llama-3-70B-shaped model (80 layers, 8 KV heads, head size 128) in bf16:
  2 × 80 × 8 × 128 × 2 = **327,680 bytes (320 KiB) per token**. A 4,096-token prompt is
  about **1.34 GB**; at 400 Gb/s (50 GB/s) that takes about **27 ms** to move from the
  prefill server to the decode server.
- **Check:** a few hundred KB per token is typical for 70B-class models with grouped KV heads.

### 7. Oversubscription, bisection and leaf-spine sizing

- **Oversubscription** at a switch = downlink capacity ÷ uplink capacity. 1:1 means every host
  can send across the fabric at full rate at once. Ratios multiply across tiers.
- **Worst-case rate per host** = host link rate ÷ oversubscription.
- **Bisection bandwidth** (full) = hosts ÷ 2 × link rate.
- **Two-tier leaf-spine at 1:1 with switches of radix k** (k ports each): each leaf uses k ÷ 2
  ports down and k ÷ 2 up. Most hosts = k × k ÷ 2. Leaves = hosts ÷ (k ÷ 2). Spines = k ÷ 2
  when the fabric is full (fewer when it isn't: spines = leaves × (k ÷ 2) ÷ k).
- **Three tiers at 1:1:** most hosts = k × k × k ÷ 4.
- **Example:** 512 GPUs, 64-port switches, 1:1: leaves = 512 ÷ 32 = **16**, uplinks =
  16 × 32 = 512, spines = 512 ÷ 64 = **8**, **24 switches**, 512 leaf-spine links and
  **1,024 optics** (one each end). 8,192 GPUs on 64-port switches is past 64 × 64 ÷ 2 = 2,048,
  so it needs three tiers: 256 leaves, 256 spines, 128 super-spines, **640 switches**.
- **Example (oversubscription):** a leaf with 48 host ports and 16 uplinks at the same speed is
  48 ÷ 16 = **3:1**; at 400 Gb/s each host gets 400 ÷ 3 = **133 Gb/s** in the worst case.
- **Check:** links between tiers always come in pairs of ends: optics = 2 × links.

### 8. Frame and encapsulation overhead, and MTU

- **On the wire, every Ethernet frame costs** its IP packet + 14 bytes Ethernet header +
  4 bytes FCS + 8 bytes preamble + 12 bytes inter-frame gap = packet + **38 bytes**.
- **TCP payload per packet** = MTU − 20 (IP) − 20 (TCP), less any TCP options.
- **Efficiency** = payload ÷ bytes on the wire.
- **VXLAN adds 50 bytes**: outer Ethernet 14 + outer IP 20 + UDP 8 + VXLAN 8 on the wire. For the
  underlay's IP MTU, the 14 that counts is the inner frame's Ethernet header, which now rides inside
  the outer IP packet; it's the same size, so the sum is 50 either way. The underlay's IP MTU must
  be at least the tenant's IP MTU + 50.
- **Example:** MTU 1500: 1,460 ÷ 1,538 = **94.9%**. MTU 9000: 8,960 ÷ 9,038 = **99.1%**.
  A tenant MTU of 1500 over VXLAN needs an underlay MTU of at least **1550**.
- **Check:** jumbo frames save about 4 percentage points, and many fewer packets to process.

### 9. ECMP collision odds

- **Chance that N flows on M equal paths all get their own path** (N ≤ M) =
  M × (M − 1) × … × (M − N + 1) ÷ M^N.
- **Chance of a perfectly even split** of N flows on 2 paths = (N choose N ÷ 2) ÷ 2^N.
- **Example:** 2 large flows on 2 uplinks share one uplink half the time (**50%**). 4 flows on
  4 paths all land on separate paths only 4 × 3 × 2 × 1 ÷ 256 = **9.4%** of the time. 8 flows on
  2 uplinks split exactly 4 and 4 in only 70 ÷ 256 = **27%** of layouts.
- **Check:** with many small flows the split evens out; with a few large ones it rarely does.

### 10. Incast, buffers and bandwidth-delay product

- **Incast:** N senders at line rate into one port of the same rate. The queue grows at
  (N − 1) × rate. Peak queue = (N − 1) × bytes each sends. Drain time = peak ÷ rate.
  If the peak is bigger than the buffer, the rest is dropped (or paused, on a lossless fabric).
- **Bandwidth-delay product (BDP)** = rate × round-trip time: the bytes in flight needed to
  keep a link full.
- **Example:** 3 senders each send 1 MB at 100 Gb/s into one 100 Gb/s port: peak queue
  2 × 1 MB = **2 MB**, which drains in 2 MB ÷ 12.5 GB/s = **160 µs**. BDP at 400 Gb/s with a
  10 µs round trip = 50 GB/s × 0.00001 s = **500 KB**.
- **Check:** if all senders were one sender, there would be no queue at all.

### 11. Tail latency, utilization and latency budgets

- **Slowest of N:** if each of N flows (or GPUs) is slow with chance p, the chance that at
  least one is slow = 1 − (1 − p)^N. A synchronized job waits for that one.
- **Utilization and queueing (simple single queue):** at load ρ (0 to 1), the average number of
  packets in the system = ρ ÷ (1 − ρ). It explodes as ρ nears 1.
- **Latency budget, one way** ≈ 2 × NIC time + switch hops × switch latency + one
  serialization delay + cable segments × meters × 5 ns.
- **Example:** with 1,000 flows each slow 0.1% of the time, **63%** of steps have at least one
  slow flow. At 0.01% it is still **9.5%**. A port at 90% load holds about **9** packets on
  average. With 1 µs per NIC, 3 hops of 700 ns, a 4 KB packet at 400 Gb/s and four 30 m cables,
  one way is about **4.8 µs** (the switch and NIC numbers are illustrative).
- **Capacity before a drain:** the links that stay up in a group (for example a leaf's uplinks)
  carry the drained link's traffic. Load on each after = total load on the group ÷ links left;
  utilization = that ÷ link speed; headroom = link speed − load. Above about 80%, bursts queue and
  drop, so say so, and suggest draining at a quieter time, moving traffic off gently first, or
  watching the remaining links, with a stop condition such as drops or a rising p99. Example: two
  400G uplinks at 180 Gb/s each (45%); drain one and the other carries **360 Gb/s (90%)**, with
  headroom down from 440 to **40 Gb/s**.
- **Percentiles from a list of measurements** (for example ping times pasted in or attached): sort
  them; the p-th percentile is the value at position p% of the way through the sorted list (for
  1,000 samples, p99 is the 990th). Report count, min, p50, p90, p99, p99.9 (when there are at
  least 1,000 samples), max and mean, and say how many times bigger p99 is than p50.
- **Check:** 1 − (1 − p)^N is about N × p when N × p is small. For percentiles, p50 sits between
  min and max, and in a heavy tail the mean is above p50.

### 12. Compute time per step, and what the network can hide

- **Formula:** training compute per step ≈ 6 × active parameters × tokens per step (the "6ND"
  rule: 2 forward, 4 backward). Time = that ÷ (GPUs × peak FLOP/s per GPU × utilization, often
  called MFU, typically 30% to 50%). The backward pass is about two thirds of it.
- **Overlap:** gradient traffic that runs once per step can hide behind the backward pass, so
  it costs nothing while its busiest link time is shorter than backward. Traffic that runs every
  layer (tensor parallel, expert all-to-all) sits on the critical path and can't hide this way.
- **Ask for:** active parameters (for a mixture-of-experts model, only the experts each token
  uses), tokens per step (global batch × sequence length), GPU count, peak FLOP/s, utilization.
- **Example:** 12.9B active parameters, 2,097,152 tokens per step, 64 GPUs at 989 TFLOP/s and
  40%: 6 × 12.9 × 10^9 × 2,097,152 ÷ (64 × 989 × 10^12 × 0.4) ≈ **6.4 s**, backward ≈ **4.3 s**.
  A busiest-link gradient time of 0.78 s hides; 5 s would not.
- **Check:** compute doesn't depend on how the job is split across GPUs, only on how many there
  are and how busy they run.

## When the question doesn't fit

Say which calculation it is closest to, write the formula in words, and work it the same way:
givens, steps with units, a check, and what it means for the network.
