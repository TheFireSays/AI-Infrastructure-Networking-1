# Formula sheet

Symbols: N ranks, S buffer bytes, M nodes, G or N GPUs per node, B array bytes, k switch radix,
α latency, β = 1/bandwidth, P parameters, T tokens per GPU per step. Rates in bytes/s unless noted.

## Units
- GB/s = Gb/s ÷ 8 · serialization = bytes × 8 ÷ bit rate · propagation ≈ 5 ns × meters

## Compute (only what the network needs)
- weight bytes = P × bytes/element · Adam mixed-precision state ≈ 16·P bytes
- training FLOPs ≈ 6·P·D · matmul [M,K]×[K,N] = 2·M·K·N FLOPs
- ridge point = peak FLOP/s ÷ bandwidth · DP hides if 1.5·T ≥ peak ÷ NIC bytes/s

## Collectives (bandwidth-optimal, per rank)
| Collective | Bytes sent per rank | busbw factor |
| --- | --- | --- |
| all-gather, reduce-scatter, all-to-all | (N−1)/N × S | (N−1)/N |
| all-reduce | 2(N−1)/N × S | 2(N−1)/N |
| broadcast, reduce | ≈ S | 1 |

- alpha-beta: T(n) = α + n·β (+ n·γ) · n½ = α/β
- ring all-reduce: T = 2(N−1)·α + 2(N−1)/N·S·β (+ (N−1)/N·S·γ) · tree latency ≈ 2·log₂N·α
- nccl-tests: algbw = S/t · busbw = algbw × factor
- hierarchical all-reduce: cross-node bytes per GPU = 2(M−1)/M × S/G
- SU switch traffic, all-gather (idealized replicating switches):
  node switch in = B/M + B(M−1)/M = B; out = B/M + N(B − B/(MN)) = NB;
  spine in = M·B/M = B; out = M·B(M−1)/M = B(M−1).
  Reduce-scatter swaps in and out; all-reduce = RS + AG.
  T_node = BN/(N·W_gpu) = B/W_gpu · T_spine = B(M−1)/(M·N·W_nic)
- SHARP all-reduce on one switch: switch in = out = NB; each GPU sends and receives B; T = B/W

## Topology
- full bisection = hosts/2 × rate · oversubscription = down capacity ÷ up capacity
- 2-tier 1:1 Clos: hosts ≤ k²/2, leaves = hosts/(k/2), spines = leaves·(k/2)/k
- 3-tier fat-tree: hosts ≤ k³/4, 5k²/4 switches
- k-ary d-dim torus: k^d nodes, 2d links/node, diameter d·⌊k/2⌋, bisection 2·k^(d−1) links

## Transport
- Little: L = λW · M/M/1: L = ρ/(1−ρ), W = 1/(μ−λ) · P(any slow) = 1 − (1−p)^flows
- incast: queue growth (N−1)·R, peak ≈ (N−1)·bytes, drain = peak/R
- ECN: p = Pmax(q − Kmin)/(Kmax − Kmin) · Kmin ≈ rate × feedback delay
- PFC headroom ≈ 2·(delay × rate) + 2·MTU + response delays × rate
- RoCE efficiency = payload/(payload + 82) · go-back-N goodput ≈ 1/(1 + p·W)
- BDP = rate × RTT · one-way ≈ 2·NIC + hops·switch + serialization + meters × 5 ns

## Optics and reliability
- dBm = 10·log₁₀(mW) · margin = (Tx − Rx sens) − loss · errored bits/s = BER × bit rate
- cluster MTBF = 1/(parts × rate) · Young: τ ≈ √(2·C·MTBF)

Sources: the curriculum's Math addendum (itself citing ZeRO, Kaplan et al., Roofline, Thakur et al.,
nccl-tests PERFORMANCE.md, DCQCN SIGCOMM 2015) and How to Scale Your Model, GPU chapter.
