# Capstone sample answer, part 1

One worked answer to the brief in lecture 12.1. Yours can differ and still score full marks, as long as its numbers are shown and its choices have reasons. Finish your own workbook and score it with the [rubric](rubric.md) before you read on.

## 1. Sizes by hand

- **Training state:** 46.7 × 10⁹ × 16 bytes ≈ 747 GB. More than one GPU (80 GB) and more than one server's 640 GB, so the state must be split across servers.
- **Compute per step:** 6 × 12.9 × 10⁹ × 2,097,152 tokens ÷ (64 × 989 × 10¹² × 0.4) ≈ 6.4 s.
- **Expert gradients:** 45.1 × 10⁹ ÷ 8 × 2 bytes ≈ 11.3 GB per GPU when each GPU holds one expert of every layer.
- **Every layer:** the expert all-to-all (dispatch and combine, forward and backward), and tensor parallel if used. It sits on the critical path. **Once per step:** the gradient all-reduce, which overlaps with the backward pass, about two thirds of compute, 4.3 s.

## 2. Placements compared

From the team's table in the workbook.

Also worth asking the team about: a 4-stage pipeline (pp 4, dp 16, ep 8, FSDP), busiest NIC 0.17 s, 95% on rail.

| | Verdict | The number that decided it |
| --- | --- | --- |
| A | **Chosen** | Fits (11.7 GB), all-to-all on NVLink, 0.78 s of gradient traffic on the busiest NIC hides behind 4.3 s of backward, apart from the last gradient bucket, a few hundredths of a second |
| B | Rejected | 115.8 GB of state per GPU; doesn't fit in 80 GB |
| C | Fallback | Saves 0.42 s on the NIC, but the 2-stage bubble with 16 micro-batches idles the GPUs for about 0.4 s. A wash while the NIC time hides anyway |
| pp 4 | Rejected | Saves more NIC time (0.17 s), but a 4-stage bubble with 32 micro-batches is 3 ÷ 35 of the step, about 0.6 s of idle GPUs, to save time that was already hidden |
| D | Rejected | Adds 4.4 TB of tensor-parallel NVLink traffic per step for no memory or network gain |
| E | Rejected | 2.2 TB of all-to-all per step crosses the servers, every layer, on the critical path; only 44% on rail |

**Where each kind runs in A:** the expert all-to-all (3.8 TB per step) stays inside each server on NVLink, because it runs every layer. The expert gradient rings (1.9 TB) and the dense gradient ring (76 GB leaving the servers) cross the fabric, because they run once per step and overlap with backward.

**Stress tests:**

- **One expert with twice the tokens of each other expert:** the hottest GPU receives 1.33 times the average all-to-all; the busiest NVLink goes from 0.15 s to 0.20 s. Inside the server, so the fabric note doesn't change; the team should watch expert balance.
- **200G NICs:** the busiest NIC takes 1.56 s, still inside the backward pass. A still mostly hides at 100G (3.1 s), with a little more of the last bucket showing; only on slower links would C become the better choice.
- **55% MFU:** compute drops to about 4.7 s and backward to about 3.1 s; 0.78 s still hides. No change.

## 3. Server to server

Each server sends its share of the gradient rings to the next: about 246 GB per step, 38.5 GB/s averaged over the 6.4 s step, 10% of its 400 GB/s. The busiest server pair carries 38.5 GB/s.

The pattern is a ring of servers. The all-to-alls stay inside each server. The gradient rings run GPU i of each server to GPU i of the next, one ring per rail. NCCL would use both directions and several channels (module 3), which spreads the same bytes more evenly.

## 4. Fabric requirements note

**Job:** 64-GPU mixture-of-experts training, placement A (64-way data parallel with FSDP, 8 experts per server on NVLink).

- **Ports and speeds:** 64 × 400G, one NIC per GPU, grouped into 8 rails by GPU index.
- **Topology:** rail-optimized two-tier. 96% of the bytes leaving a server go GPU i to GPU i, so one leaf per rail carries them in one hop. A spine layer joins the rails for the remaining 4% and for jobs that aren't rail-aligned.
- **Oversubscription:** none at the rail leaves. The average load is 10% of each server's NICs, but each gradient sync arrives as a burst at line rate on all 8 rails at once, and the busiest NIC needs 0.78 s of its 4.3 s window. Spine oversubscription of 2:1 is acceptable for this job alone; for a shared cluster, build it non-blocking.
- **Biggest risk:** a placement change. If the team adds tensor parallel without shrinking the expert groups (placement E), 2.2 TB of all-to-all per step crosses the fabric every layer, with only 44% on rail, and the busiest NIC needs 1.03 s on the critical path. Ask the team to rerun this analysis before any placement change.

Looking ahead (not scored; Course 2 teaches these):

- **Lossless:** all of it is RDMA (NCCL over RoCEv2). One lossless traffic class with PFC and ECN, and a separate class for congestion notifications. Course 2 sets this up.
- **Monitor:** PFC pause frames and ECN marks per port; NCCL bus bandwidth per rail from a scheduled all-reduce test; link errors and flaps on the GPU-facing ports.

## 5. Score

Against the rubric, this answer scores 20 of 20. Common ways to lose points: leaving the all-to-all on the fabric without comment, rejecting a placement with no number, or a note that says "high bandwidth, low latency" without saying how much and where.
