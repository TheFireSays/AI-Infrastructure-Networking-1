"""Units and the compute math a network engineer needs to size traffic (Math addendum Units, A1-A4, B6)."""
from __future__ import annotations

from .core import Calc, Param, calculator
from . import units as U

DTYPE_BYTES = {"fp64": 8, "fp32": 4, "tf32": 4, "bf16": 2, "fp16": 2, "fp8": 1, "int8": 1, "fp4": 0.5, "int4": 0.5}


@calculator(
    "convert",
    "Convert a rate between Gb/s and GB/s, or a size between decimal and binary prefixes.",
    "units",
    [
        Param("rate", "rate", "a link or bus rate, e.g. 400Gbps or 50GB/s"),
        Param("size", "bytes", "a size, e.g. 16MiB or 1GB"),
    ],
)
def convert(rate=None, size=None):
    c = Calc("convert", "Unit conversion")
    if rate is not None:
        c.given("rate", rate, "rate")
        c.step("Bytes per second", "bits per second ÷ 8", rate, "rate", key="rate")
        c.step("Bits per second", "bytes per second × 8", rate * 8, "bits_per_s")
    if size is not None:
        c.given("size", size, "bytes")
        c.step("Decimal", "bytes ÷ 10^9", size / 1e9, "num", work="GB", key="GB")
        c.step("Binary", "bytes ÷ 2^30", size / 2**30, "num", work="GiB", key="GiB")
        c.step("Bits", "bytes × 8", size * 8, "count")
    if rate is None and size is None:
        raise ValueError("convert: give --rate and/or --size")
    c.note("Link speeds are bits/s; NCCL and memory are bytes/s. GiB is about 7% larger than GB.")
    return c


@calculator(
    "wire-time",
    "Serialization delay (bytes × 8 ÷ rate), propagation (≈5 ns per meter of fiber) and transfer time.",
    "units",
    [
        Param("size", "bytes", "packet or message size", required=True),
        Param("rate", "rate", "line rate", required=True),
        Param("length", "length", "fiber/cable length (optional)", default=0),
        Param("ns-per-m", "float", "propagation ns per meter", default=5.0),
    ],
)
def wire_time(size, rate, length, ns_per_m):
    c = Calc("wire-time", "Serialization and propagation")
    c.given("size", size, "bytes")
    c.given("rate", rate, "rate")
    ser = c.step("Serialization", "bytes × 8 ÷ bit rate", size / rate, "time",
                 work=f"{U.fmt_count(size)} × 8 ÷ {U.fmt_bits(rate * 8)}/s", key="serialization")
    if length:
        c.given("length", length, "length")
        prop = c.step("Propagation", f"meters × {ns_per_m:g} ns", length * ns_per_m * 1e-9, "time", key="propagation")
        c.step("Serialization + propagation", "ser + prop", ser + prop, "time", key="total")
    return c


@calculator(
    "param-bytes",
    "Model size to bytes: weights, gradients (the all-reduce S), and Adam mixed-precision training state (~16 B/param).",
    "compute",
    [
        Param("params", "count", "number of parameters, e.g. 70B", required=True),
        Param("dtype", "choice", "weight/gradient format", default="bf16", choices=tuple(DTYPE_BYTES)),
        Param("gpu-memory", "bytes", "HBM per GPU to compare with (optional), e.g. 80GB"),
    ],
)
def param_bytes(params, dtype, gpu_memory=None):
    c = Calc("param-bytes", "Bytes per parameter")
    c.given("parameters", params, "count")
    b = DTYPE_BYTES[dtype]
    c.given(f"bytes per {dtype}", b, "num")
    w = c.step("Weight bytes", f"params × {U.fmt_num(b)}", params * b, "bytes", key="weights")
    c.step("Gradient bytes per step (S for the DP all-reduce)", f"params × {U.fmt_num(b)}", params * b, "bytes", key="gradients")
    st = c.step("Training state, Adam mixed precision", "params × 16 (2 w + 2 g + 4 master + 4 + 4 Adam)", params * 16, "bytes",
                key="train_state")
    if gpu_memory:
        c.given("HBM per GPU", gpu_memory, "bytes")
        c.step("GPUs just to hold training state", "train state ÷ HBM", st / gpu_memory, "num", key="gpus_for_state")
        c.step("GPUs just to hold weights", "weights ÷ HBM", w / gpu_memory, "num")
    c.note("16 B/param (before activations) is the breakdown from the ZeRO paper; every shard boundary becomes network traffic.")
    return c


@calculator(
    "train-flops",
    "Training compute with 6·N·D, and wall-clock on a GPU count at a given MFU.",
    "compute",
    [
        Param("params", "count", "N = parameters", required=True),
        Param("tokens", "count", "D = training tokens", required=True),
        Param("gpus", "int", "number of GPUs", default=1024),
        Param("peak-flops", "float", "peak FLOP/s per GPU (H100 bf16 dense ≈ 989e12)", default=989e12),
        Param("mfu", "pct", "model FLOPs utilization", default=0.4),
    ],
)
def train_flops(params, tokens, gpus, peak_flops, mfu):
    c = Calc("train-flops", "Training time from 6ND")
    c.given("N", params, "count")
    c.given("D", tokens, "count")
    c.given("GPUs", gpus, "count")
    c.given("peak", peak_flops, "flops_rate")
    c.given("MFU", mfu, "pct")
    f = c.step("Training FLOPs", "6 × N × D", 6 * params * tokens, "flops", key="flops")
    eff = c.step("Useful FLOP/s per GPU", "peak × MFU", peak_flops * mfu, "flops_rate")
    gs = c.step("GPU-seconds", "FLOPs ÷ useful FLOP/s", f / eff, "num")
    c.step("GPU-hours", "GPU-seconds ÷ 3600", gs / 3600, "count", key="gpu_hours")
    c.step("Wall-clock", "GPU-seconds ÷ GPUs", gs / gpus, "time", key="wall_clock")
    c.note("Any exposed communication is MFU lost on every GPU at once: 10% exposed comms = 10% of this wall-clock.")
    return c


@calculator(
    "ridge",
    "Roofline ridge point (FLOPs per byte) = peak FLOP/s ÷ bandwidth: the intensity needed to stop waiting on that link.",
    "compute",
    [
        Param("bandwidth", "rate", "memory or link bandwidth, e.g. 3.35TB/s, 450GB/s, 400Gbps", required=True),
        Param("peak-flops", "float", "peak FLOP/s (H100 bf16 dense ≈ 989e12)", default=989e12),
    ],
)
def ridge(bandwidth, peak_flops):
    c = Calc("ridge", "Roofline ridge point")
    c.given("peak", peak_flops, "flops_rate")
    c.given("bandwidth", bandwidth, "rate")
    c.step("Ridge point", "peak FLOP/s ÷ bytes/s", peak_flops / bandwidth, "num", work="FLOPs per byte", key="ridge")
    return c


@calculator(
    "dp-overlap",
    "Minimum tokens per GPU per step for a data-parallel gradient all-reduce to hide behind compute "
    "(intensity 6PT ÷ 4P = 1.5T ≥ peak ÷ NIC bandwidth).",
    "compute",
    [
        Param("nic-rate", "rate", "per-GPU scale-out rate", default="400Gbps"),
        Param("peak-flops", "float", "peak FLOP/s per GPU", default=989e12),
        Param("mfu", "pct", "MFU to apply to peak (1 = use peak, as in the addendum)", default=1.0),
    ],
)
def dp_overlap(nic_rate, peak_flops, mfu):
    c = Calc("dp-overlap", "Tokens per GPU needed to hide the DP all-reduce")
    c.given("NIC rate", nic_rate, "rate")
    c.given("peak", peak_flops, "flops_rate")
    c.assume("bf16 gradients (2P bytes); ring all-reduce sends ≈ 2 × 2P = 4P bytes per GPU; compute is 6·P·T FLOPs.")
    r = c.step("Ridge point for the NIC", "peak × MFU ÷ NIC bytes/s", peak_flops * mfu / nic_rate, "num", work="FLOPs/byte")
    c.step("Step intensity", "6PT ÷ 4P = 1.5·T", 1.5, "num", work="FLOPs per byte per token")
    c.step("Minimum tokens per GPU per step", "T ≥ ridge ÷ 1.5", r / 1.5, "count", key="tokens")
    c.note("Below this the step waits on the network unless you shard differently (FSDP/TP/PP) or add bandwidth.")
    return c


@calculator(
    "parallelism-traffic",
    "Bytes per GPU put on the wire by DP, FSDP/ZeRO-3, TP, PP or EP (MoE).",
    "compute",
    [
        Param("kind", "choice", "parallelism", required=True, choices=("dp", "fsdp", "tp", "pp", "ep")),
        Param("params", "count", "P = parameters held by the group (dp, fsdp)"),
        Param("ranks", "int", "N = ranks in the group (dp, fsdp, ep)", default=8),
        Param("micro-batch", "int", "b (tp, pp)", default=1),
        Param("seq", "int", "s = sequence length (tp, pp)", default=4096),
        Param("hidden", "int", "h = hidden size (tp, pp, ep)", default=8192),
        Param("layers", "int", "transformer layers (tp, ep: totals over all layers)", default=1),
        Param("tokens", "count", "tokens routed (ep)", default=4096),
        Param("top-k", "int", "experts per token (ep)", default=2),
        Param("dtype", "choice", "activation/gradient format", default="bf16", choices=tuple(DTYPE_BYTES)),
        Param("rate", "rate", "link rate to turn bytes into time (optional)"),
    ],
)
def parallelism_traffic(kind, params, ranks, micro_batch, seq, hidden, layers, tokens, top_k, dtype, rate=None):
    c = Calc("parallelism-traffic", f"{kind.upper()} traffic per GPU")
    e = DTYPE_BYTES[dtype]
    if kind in ("dp", "fsdp"):
        if params is None:
            raise ValueError("dp/fsdp need --params")
        c.given("P", params, "count")
        c.given("N", ranks, "count")
        g = c.step("Gradient/weight bytes", f"P × {U.fmt_num(e)}", params * e, "bytes")
        if kind == "dp":
            b = c.step("All-reduce bytes per GPU per step", "2(N-1)/N × 2P", 2 * (ranks - 1) / ranks * g, "bytes", key="bytes")
        else:
            b = c.step("All-gather fwd + all-gather bwd + reduce-scatter grads, per GPU per step", "3(N-1)/N × 2P",
                       3 * (ranks - 1) / ranks * g, "bytes", key="bytes")
            c.note("FSDP/ZeRO-3 moves about 1.5× the bytes of plain DP (ZeRO paper).")
    elif kind == "tp":
        c.given("b·s·h", f"{micro_batch}·{seq}·{hidden}", "text")
        one = c.step("One activation all-reduce", f"b × s × h × {U.fmt_num(e)}", micro_batch * seq * hidden * e, "bytes")
        per_layer = c.step("Per layer (2 forward + 2 backward all-reduces)", "4 × one", 4 * one, "bytes")
        b = c.step(f"Over {layers} layer(s), all-reduce input per micro-batch", "per layer × layers", per_layer * layers, "bytes",
                   key="bytes")
        c.note("This volume is why TP stays inside the NVLink domain.")
    elif kind == "pp":
        b = c.step("Point-to-point per micro-batch per stage boundary", f"b × s × h × {U.fmt_num(e)}",
                   micro_batch * seq * hidden * e, "bytes", key="bytes")
    else:
        b = c.step("All-to-all dispatch bytes per MoE layer (forward)", f"tokens × top-k × h × {U.fmt_num(e)}",
                   tokens * top_k * hidden * e, "bytes")
        b = c.step("Dispatch + combine per MoE layer (forward)", "2 × dispatch", 2 * b, "bytes")
        b = c.step("Forward + backward per MoE layer", "2 × forward", 2 * b, "bytes")
        b = c.step(f"Over {layers} MoE layer(s)", "per layer × layers", b * layers, "bytes")
        b = c.step(f"Share that leaves the GPU (routing even over N = {ranks})", "(N-1)/N × total",
                   (ranks - 1) / ranks * b, "bytes", key="bytes")
        c.note("tokens = tokens on this GPU per step (micro-batches × sequence). The backward pass repeats both all-to-alls.")
    if rate:
        c.given("rate", rate, "rate")
        c.step("Time at that rate", "bytes ÷ rate", b / rate, "time", key="time")
    return c
