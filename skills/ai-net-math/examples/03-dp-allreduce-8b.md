# Example 3: Data-parallel gradient all-reduce for an 8B model on 1,024 GPUs

**Question.** We train an 8B-parameter model with pure data parallelism on 128 nodes of 8 H100s, one
400G NIC per GPU, bf16 gradients. How long does each step's gradient all-reduce take with a hierarchical
all-reduce versus a flat ring, and can it hide behind compute?

**Answer.**
- Gradients are **16 GB** per step (8e9 × 2 bytes).
- Hierarchical, rail-optimized: each GPU sends about **3.97 GB** across the network, about **81 ms** on the NIC,
  **143 ms** in all with the two NVLink phases run in sequence (α = 5 µs).
- Flat ring with every hop on the NIC: about **32 GB** per GPU, about **650 ms**. The hierarchy cuts network bytes by 8×.
- To hide the all-reduce, each GPU needs at least about **13,200 tokens per step** (ridge 19,780 FLOPs/byte ÷ 1.5).
  At 16,384 tokens per GPU and 40% MFU, compute is about **2.0 s** per step, so 143 ms hides comfortably if overlapped.

**Chain:** `param-bytes` → `hierarchical-allreduce` → `dp-overlap` (+ `train-flops` for the compute time).

```bash
python3 scripts/nmcalc.py param-bytes --params 8B --dtype bf16
python3 scripts/nmcalc.py hierarchical-allreduce --size 16GB --gpus-per-node 8 --nodes 128 --alpha 5us
python3 scripts/nmcalc.py dp-overlap
python3 scripts/nmcalc.py train-flops --params 8B --tokens 16384 --gpus 1 --mfu 40%
```

Calculator output:

### Bytes per parameter

**Given**
- parameters = 8,000,000,000
- bytes per bf16 = 2

**Steps**
1. Weight bytes: `params × 2` = **16 GB**
2. Gradient bytes per step (S for the DP all-reduce): `params × 2` = **16 GB**
3. Training state, Adam mixed precision: `params × 16 (2 w + 2 g + 4 master + 4 + 4 Adam)` = **128 GB**

**Answer**
- Weight bytes: **16 GB**
- Gradient bytes per step (S for the DP all-reduce): **16 GB**
- Training state, Adam mixed precision: **128 GB**

**Notes**
- 16 B/param (before activations) is the breakdown from the ZeRO paper; every shard boundary becomes network traffic.

### Hierarchical all-reduce, 128 nodes × 8 GPUs

**Given**
- S = 16 GB
- G (GPUs per node) = 8
- M (nodes) = 128
- NIC rate per GPU = 50 GB/s (400 Gb/s)
- scale-up rate per GPU = 450 GB/s (3.6 Tb/s)

**Assumptions**
- Rail-optimized: GPU i of every node shares rail i, so the cross-node step runs on G rails in parallel.

**Steps**
1. Intra-node reduce-scatter, bytes per GPU: `(G-1)/G × S` = **14 GB**
2. Intra-node reduce-scatter time: `(G-1)/G·S ÷ scale-up rate` = **31.11 ms**
3. Slice each GPU owns after the reduce-scatter: `S ÷ G` = **2 GB**
4. Cross-node bytes per GPU (ring all-reduce of the slice over M nodes): `2(M-1)/M × S/G` = 2 × 127/128 × 2 GB = **3.969 GB**
5. Cross-node time: `2(M-1)/M·S/G ÷ NIC rate + 2(M-1)·α` = **80.64 ms**
6. Intra-node all-gather time: `(G-1)/G·S ÷ scale-up rate` = **31.11 ms**
7. Total hierarchical time (phases in sequence): `t_RS + t_cross + t_AG` = **142.9 ms**
8. Flat ring over all GPUs, bytes per GPU on the NIC: `2(GM-1)/(GM) × S` = **31.97 GB**
9. Flat ring time if every hop crosses the NIC: `flat bytes ÷ NIC rate + 2(GM-1)·α` = **649.6 ms**
10. Network bytes saved by the hierarchy: `flat ÷ cross-node` = **8.055** ×

**Answer**
- Cross-node bytes per GPU (ring all-reduce of the slice over M nodes): **3.969 GB**
- Cross-node time: **80.64 ms**
- Total hierarchical time (phases in sequence): **142.9 ms**
- Flat ring over all GPUs, bytes per GPU on the NIC: **31.97 GB**
- Flat ring time if every hop crosses the NIC: **649.6 ms**

**Notes**
- The hierarchy cuts network bytes by about the node size G; rails keep each slice on its own leaf.

### Tokens per GPU needed to hide the DP all-reduce

**Given**
- NIC rate = 50 GB/s (400 Gb/s)
- peak = 9.89e+14 FLOP/s

**Assumptions**
- bf16 gradients (2P bytes); ring all-reduce sends ≈ 2 × 2P = 4P bytes per GPU; compute is 6·P·T FLOPs.

**Steps**
1. Ridge point for the NIC: `peak × MFU ÷ NIC bytes/s` = **19,780** FLOPs/byte
2. Step intensity: `6PT ÷ 4P = 1.5·T` = **1.5** FLOPs per byte per token
3. Minimum tokens per GPU per step: `T ≥ ridge ÷ 1.5` = **13,187**

**Answer**
- Minimum tokens per GPU per step: **13,187**

**Notes**
- Below this the step waits on the network unless you shard differently (FSDP/TP/PP) or add bandwidth.

### Training time from 6ND

**Given**
- N = 8,000,000,000
- D = 16,384
- GPUs = 1
- peak = 9.89e+14 FLOP/s
- MFU = 40%

**Steps**
1. Training FLOPs: `6 × N × D` = **7.86e+14 FLOPs**
2. Useful FLOP/s per GPU: `peak × MFU` = **3.96e+14 FLOP/s**
3. GPU-seconds: `FLOPs ÷ useful FLOP/s` = **1.988**
4. GPU-hours: `GPU-seconds ÷ 3600` = **0.0005522**
5. Wall-clock: `GPU-seconds ÷ GPUs` = **1.988 s**

**Answer**
- Training FLOPs: **7.86e+14 FLOPs**
- GPU-hours: **0.0005522**
- Wall-clock: **1.988 s**

**Notes**
- Any exposed communication is MFU lost on every GPU at once: 10% exposed comms = 10% of this wall-clock.

