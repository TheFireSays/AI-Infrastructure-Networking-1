---
name: ai-net-math
description: Answers AI/GPU networking math questions asked in plain English and shows the work step by step. Use whenever a question asks how many bytes, how long, how many switches/optics/links, what bandwidth, what ratio or what margin for AI training or inference networks, including collectives (all-reduce, all-gather, reduce-scatter, all-to-all, SHARP), switch ingress/egress in a scalable unit, alpha-beta timing, nccl-tests algbw/busbw, hierarchical and rail-optimized all-reduce, parallelism traffic (DP, FSDP, TP, PP, MoE), bisection and oversubscription, Clos/fat-tree and torus sizing, Gb vs GB and bf16/fp8 bytes, queueing, incast, ECN, PFC headroom, RoCE efficiency, BDP, latency budgets, optical link budgets, BER/FEC, and checkpoint intervals. Also use for quiz or textbook questions such as those in How to Scale Your Model.
---

# AI networking math

You turn a word problem into numbers, run tested calculators, and explain each step.
**The model explains; the code does the arithmetic.** Never compute a number in your head
or in prose when a calculator covers it. If no calculator fits, write a short Python snippet,
run it, and show it (see "When nothing fits").

## Procedure

1. **Read the question and pull out the givens.** Write each one as a symbol with a value and
   a unit: `M = 32 nodes`, `B = 1 GB`, `rate = 400 Gb/s`. Watch the classic traps:
   - **b vs B.** Link speeds are bits/s; NCCL, memory and message sizes are bytes. 400 Gb/s = 50 GB/s.
   - **GB vs GiB.** GB = 10^9, GiB = 2^30 (about 7% larger). Use what the question uses.
   - **Bytes per element.** fp32 4, bf16/fp16 2, fp8 1, fp4 0.5. "Gradients of a 70B model in bf16" is 140 GB.
   - **One direction vs both.** NVLink "900 GB/s" on H100 is both directions; 450 GB/s each way.
   - **Per GPU vs per node vs per switch.** Say which one every rate and byte count is.
2. **Name any assumption you add** (a default rate, a topology detail, an idealized switch).
   Use `references/hardware.md` for common defaults and say they are illustrative.
3. **Pick the calculator(s)** from the routing table below. Run `--help` if unsure of a parameter.
4. **Run it** from this skill's folder:
   ```bash
   python3 scripts/nmcalc.py <calculator> --param value ...          # Markdown steps
   python3 scripts/nmcalc.py <calculator> --param value ... --json   # for chaining
   ```
   Values take units: `1GB`, `64MiB`, `400Gbps`, `50GB/s`, `5us`, `100m`, `70B`, `40%`.
   Negative numbers need `=`: `--tx=-1`.
5. **Answer in this shape:**
   - **Answer first**, one or two lines, symbolic if the question is symbolic.
   - **Givens and assumptions.**
   - **Steps**, numbered, each with the formula, the numbers put in, and the result,
     taken from the calculator's output. Add one plain-language sentence per step on *why*.
   - **Check**: a sanity check (units cancel, limits make sense, e.g. N → ∞ or M = 1).
   - **Network takeaway**: one or two sentences on what it means for a fabric design.
6. **Symbolic questions** (letters, no numbers, like "M nodes and N GPUs per node"):
   give the algebra using the `formula` strings the calculator prints, then run it with a
   realistic instance (say M = 32, N = 8, B = 1 GB, H100-class rates) and show that the numbers
   match the algebra. State that the instance is an example.

## Routing table

| Question is about | Calculator | Key parameters |
| --- | --- | --- |
| Gb/s vs GB/s, GB vs GiB | `convert` | `--rate`, `--size` |
| Serialization or propagation delay | `wire-time` | `--size --rate --length` |
| Model size to bytes, gradient size, training state | `param-bytes` | `--params 70B --dtype bf16` |
| Training FLOPs, GPU-hours, days (6ND) | `train-flops` | `--params --tokens --gpus --mfu` |
| Roofline ridge, FLOPs per byte | `ridge` | `--bandwidth --peak-flops` |
| Tokens per GPU to hide the DP all-reduce | `dp-overlap` | `--nic-rate` |
| Traffic from DP, FSDP, TP, PP, EP/MoE | `parallelism-traffic` | `--kind` + its inputs |
| Bytes per rank for any collective, busbw factor | `collective-bytes` | `--op --ranks --size [--rate]` |
| Message time, n½, achieved bandwidth | `alpha-beta` | `--size --rate --alpha` |
| Ring all-reduce time (latency + bandwidth) | `ring-allreduce` | `--ranks --size --rate --alpha` |
| Reading nccl-tests output | `nccl-bw` | `--op --ranks --size --time --link-rate` |
| Hierarchical / rail all-reduce vs flat ring | `hierarchical-allreduce` | `--size --gpus-per-node --nodes` |
| Bytes in/out of node switch and spine in a scalable unit (SU) | `switch-collective` | `--op --nodes --gpus-per-node --size` |
| In-network (SHARP/NVLS) all-reduce | `sharp-allreduce` | `--ranks --size --rate` |
| Oversubscription ratio, worst-case host rate | `oversubscription` | `--down-ports --up-ports` |
| Bisection bandwidth | `bisection` | `--hosts --rate` |
| Leaves, spines, super-spines, optics, rails | `clos` | `--hosts --radix --gpus-per-node` |
| Torus nodes, diameter, bisection | `torus` | `--k --dims` |
| Port queue vs load (M/M/1, Little's law) | `mm1` | `--load --rate --packet` |
| Chance one of many flows is slow | `tail-prob` | `--flows --p` |
| Incast queue, fill and drain | `incast` | `--senders --size --buffer` |
| ECN marking probability, Kmin | `ecn` | `--kmin --kmax --pmax --queue` |
| PFC headroom | `pfc-headroom` | `--length --rate --mtu` |
| RoCEv2 efficiency, go-back-N under loss | `roce-efficiency` | `--payload --loss --window` |
| Bandwidth-delay product | `bdp` | `--rate --rtt` |
| One-way latency budget (bottom-up α) | `latency-budget` | `--hops --switch-latency ...` |
| dBm ↔ mW | `dbm` | `--mw` or `--dbm` |
| Optical margin | `link-budget` | `--tx --rx-sens --km --connectors` |
| Errored bits/s, FEC headroom | `ber` | `--ber --rate` |
| MTBF, checkpoint interval | `checkpoint` | `--parts --rate-per-hour --checkpoint-time` |

Questions often need two or three calculators chained, e.g. `param-bytes` (gradient size S)
→ `hierarchical-allreduce` (time) → `dp-overlap` (can it hide?). Pass values with units between them.

## Models behind the trickier calculators

- **`switch-collective`** follows How to Scale Your Model's GPU chapter: idealized switches
  that replicate (all-gather) or reduce (reduce-scatter) in the network, each byte crossing a
  link once. Node switch: all-gather ingress B, egress NB. Spine: ingress B, egress B(M−1).
  Reduce-scatter is the mirror image; all-reduce is the sum of both. Time is set by the busiest
  link. The book writes the times with a switch-level W_node; the calculator prints both forms.
- **`hierarchical-allreduce`** assumes rail-optimized wiring, so the cross-node all-reduce runs
  on every rail at once, each GPU handling S/G.
- **`ring-allreduce`** uses the Thakur/Rabenseifner/Gropp model and prints the tree latency
  term so you can say when NCCL would switch algorithms.

## When nothing fits

Derive the formula, then compute it with a short `python3 -c` (or a heredoc) and show the code
in the answer. Keep units explicit in variable names (`rate_Bps`, `size_bytes`). If the question
is a variation of an existing calculator, say which one it extends.

## Checks before you answer

- Units cancel, and every Gb/GB conversion happened exactly once.
- Limits behave: N = 1 gives no traffic for a collective; 2(N−1)/N tends to 2.
- The headline number matches the calculator output, not a re-typed approximation.
- Illustrative constants (α, switch latency, optic powers, failure rates) are labeled as such.

## Testing the skill

```bash
python3 -m unittest discover -s tests -v
```
The tests reproduce the worked examples of the Math addendum and check the How to Scale Your
Model identities over random inputs. Python 3.9+ standard library only; nothing to install.

See `references/formulas.md` for the formula sheet and `examples/` for full worked answers.
