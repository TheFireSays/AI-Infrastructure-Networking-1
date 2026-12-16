# Example 1: SU all-gather (How to Scale Your Model, Quiz 4, Question 1)

**Question.** Consider only a single SU with M nodes and N GPUs per node. Precisely how many bytes are
ingressed and egressed by the node-level switch during an AllGather? What about the top-level switch?

**Answer.**
- Node-level switch: ingress **B**, egress **NB**. Time ≈ BN ÷ (N·W_gpu) = B ÷ W_gpu.
- Top-level (spine) switch: ingress **B**, egress **B(M−1)**. Time = B(M−1) ÷ (M·N·W_nic).
- With M = 32, N = 8, B = 1 GB, 450 GB/s NVLink and 400 Gb/s NICs per GPU (example values):
  node switch 1 GB in, 8 GB out; spine 1 GB in, 31 GB out; the spine side is the bottleneck at about 2.42 ms
  against 2.21 ms on NVLink.

**How the skill gets there.** Givens: M nodes, N GPUs per node, B = size of the gathered array, so each GPU
starts with a shard of B/(MN). Assumption (the book's): switches replicate, so each byte crosses a link once.

1. Each GPU sends its B/(MN) shard to the node switch: N × B/(MN) = **B/M in**.
2. The node switch sends that B/M up to the spine once: **B/M out**.
3. The spine returns the other M−1 nodes' data: **B(M−1)/M in**.
4. The node switch gives each GPU everything except its own shard: N(B − B/(MN)) = **NB − B/M out**.
5. Node totals: in B/M + B(M−1)/M = **B**; out B/M + NB − B/M = **NB**. Egress is N times larger, so egress sets the time.
6. Spine: B/M arrives from each of M nodes = **B in**; each node gets B(M−1)/M = **B(M−1) out**.
7. Check: with M = 1 the spine terms vanish and the node switch sends NB − B (each GPU receives B − B/N), as expected.

Network takeaway: spine egress grows with M while the per-node link stays N × NIC rate, so at SU scale the
scale-out side, not NVLink, usually sets all-gather time.

```bash
python3 scripts/nmcalc.py switch-collective --op allgather --nodes 32 --gpus-per-node 8 --size 1GB
```

Calculator output:

### allgather in one SU: 32 nodes × 8 GPUs

**Given**
- M (nodes) = 32
- N (GPUs per node) = 8
- B (array size) = 1 GB
- scale-up rate per GPU = 450 GB/s (3.6 Tb/s)
- scale-out rate per GPU = 50 GB/s (400 Gb/s)

**Assumptions**
- Idealized switches: a switch receives each byte once and replicates it to every port that needs it (all-gather) or sums inputs before forwarding (reduce-scatter), as in How to Scale Your Model.
- Each node switch reaches the spine over its N NICs, so a node's spine link is N × scale-out rate.

**Steps**
1. Shard per GPU: `B ÷ (MN)` = **3.906 MB**
2. Node switch ingress from its GPUs: `N × B/(MN) = B/M` = **31.25 MB**
3. Node switch egress up to the spine: `B/M` = **31.25 MB**
4. Node switch ingress from the spine: `B(M-1)/M` = **968.8 MB**
5. Node switch egress to its GPUs (each gets all but its own shard): `N(B - B/(MN)) = NB - B/M` = **7.969 GB**
6. Node switch total ingress: `B/M + B(M-1)/M = B` = **1 GB**
7. Node switch total egress: `B/M + NB - B/M = NB` = **8 GB**
8. Spine ingress: `M × B/M = B` = **1 GB**
9. Spine egress: `M × B(M-1)/M = B(M-1)` = **31 GB**
10. Time on each GPU's scale-up downlink: `(B - B/(MN)) ÷ W_up` = **2.214 ms**
11. Time on each node's spine downlink: `B(M-1)/M ÷ (N·W_out)` = **2.422 ms**
12. Node-level time, book form (switch bytes ÷ switch bandwidth): `BN ÷ (N·W_up) = B ÷ W_up` = **2.222 ms**
13. Spine-level time, book form: `B(M-1) ÷ (M·N·W_out)` = **2.422 ms**
14. Bottleneck: the busiest link sets the time: `max(per-link times) → spine (scale-out)` = **2.422 ms**

**Answer**
- Node switch total ingress: **1 GB**
- Node switch total egress: **8 GB**
- Spine ingress: **1 GB**
- Spine egress: **31 GB**
- Node-level time, book form (switch bytes ÷ switch bandwidth): **2.222 ms**
- Spine-level time, book form: **2.422 ms**
- Bottleneck: the busiest link sets the time: **2.422 ms**

**Notes**
- The book's W_node is the switch's aggregate bandwidth: N × per-GPU rate for the node switch, and M × (a node's scale-out rate) for the spine. Its node-level form B ÷ W_up rounds up slightly because it charges the B/M sent to the spine against NVLink; the per-link figure is exact.
- Bandwidth only: no α (latency) term, and the levels are assumed to pipeline, so the bottleneck is a lower bound.

