# Common defaults (illustrative: check the datasheet before a design)

Use these only when a question leaves a value out, and say in the answer that you assumed it.

| Quantity | Value used | Note |
| --- | --- | --- |
| H100 SXM bf16 peak | 989 TFLOP/s dense (1,979 with sparsity) | NVIDIA H100 page, as checked for the Math addendum |
| H100 HBM bandwidth | 3.35 TB/s | same source |
| H100 NVLink | 900 GB/s total, 450 GB/s each way per GPU | `--scaleup-rate 450GB/s` |
| Scale-out NIC per GPU | 400 Gb/s (50 GB/s) | one NIC per GPU, rail-optimized |
| GPUs per node | 8 | HGX/DGX-style node |
| Nodes per scalable unit (SU) | 32 | DGX SuperPOD-style SU; confirm for the platform in question |
| 51.2 Tb/s switch radix | 128 × 400G or 64 × 800G | `--radix` depends on port speed |
| α (per message/step) | 5 µs | illustrative; `latency-budget` builds it bottom-up |
| Switch hop latency | ~700 ns | illustrative, cut-through |
| Fiber propagation | ~5 ns per meter | light at about 2/3 c in glass |
| RoCEv2 per-packet overhead | 82 B on the wire (IPv4) | 62 B headers + 20 B preamble/IFG |
| KP4 FEC | RS(544,514), ~5.8% overhead, pre-FEC limit ≈ 2.4e-4 | commonly quoted |
| Training state (Adam, mixed precision) | 16 B per parameter | ZeRO paper |
