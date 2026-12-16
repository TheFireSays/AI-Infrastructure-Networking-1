# Example 2: Single-node SHARP all-reduce (How to Scale Your Model, Quiz 4, Question 2)

**Question.** Consider a single node with N GPUs per node. Precisely how many bytes are ingressed and
egressed by the switch during an AllReduce using SHARP (in-network reductions)?

**Answer (derived here; compare with the book's own answer).**
- Switch ingress **NB** and egress **NB**; each GPU sends **B** and receives **B**.
- Time ≈ B ÷ W_gpu, against 2(N−1)/N · B ÷ W_gpu for a ring, so the ideal gain is 2(N−1)/N (1.75× at N = 8).
- With N = 8, B = 1 GB, 450 GB/s: 8 GB in, 8 GB out, about 2.22 ms versus 3.89 ms for a ring.

**Steps.** Split into reduce-scatter then all-gather.
1. RS: each GPU sends the N−1 chunks it does not own, B(N−1)/N; switch ingress B(N−1).
2. RS: the switch sums and returns each GPU the others' total for its chunk, B/N; switch egress B.
3. AG: each GPU sends its finished chunk, B/N; switch ingress B.
4. AG: the switch multicasts each chunk to the other N−1 GPUs; switch egress B(N−1).
5. Totals: in B(N−1) + B = NB; out B + B(N−1) = NB. Per GPU: B out, B in.

Network takeaway: in-network reduction halves the bytes each GPU moves at large N; real gains are smaller,
so treat 2× as an upper bound.

```bash
python3 scripts/nmcalc.py sharp-allreduce --ranks 8 --size 1GB --rate 450GB/s
```

Calculator output:

### In-switch (SHARP) all-reduce, N = 8

**Given**
- N = 8
- B = 1 GB
- per-GPU rate = 450 GB/s (3.6 Tb/s)

**Assumptions**
- The switch sums what arrives and multicasts the result; split as reduce-scatter then all-gather.

**Steps**
1. RS: switch ingress (each GPU sends the N-1 chunks it does not own): `N × B(N-1)/N = B(N-1)` = **7 GB**
2. RS: switch egress (each GPU gets the others' sum for its chunk): `N × B/N = B` = **1 GB**
3. AG: switch ingress (each GPU sends its finished chunk): `N × B/N = B` = **1 GB**
4. AG: switch egress (multicast each chunk to the other N-1 GPUs): `N × B(N-1)/N = B(N-1)` = **7 GB**
5. Switch total ingress: `B(N-1) + B = NB` = **8 GB**
6. Switch total egress: `B + B(N-1) = NB` = **8 GB**
7. Bytes each GPU sends (and receives): `B(N-1)/N + B/N = B` = **1 GB**
8. SHARP time: `B ÷ W` = **2.222 ms**
9. Ring all-reduce bytes per GPU, for comparison: `2(N-1)/N × B` = **1.75 GB**
10. Ring time: `2(N-1)/N·B ÷ W` = **3.889 ms**
11. Ideal speedup over ring: `ring ÷ SHARP = 2(N-1)/N` = **1.75** ×

**Answer**
- Switch total ingress: **8 GB**
- Switch total egress: **8 GB**
- Bytes each GPU sends (and receives): **1 GB**
- SHARP time: **2.222 ms**
- Ring time: **3.889 ms**
- Ideal speedup over ring: **1.75**

**Notes**
- Ideal speedup approaches 2×; measured gains are usually smaller, so treat this as the upper bound.

