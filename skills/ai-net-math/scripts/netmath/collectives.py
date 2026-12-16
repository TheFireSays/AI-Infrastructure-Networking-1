"""Collective communication math: bytes per rank, alpha-beta time, ring, hierarchical,
switch-level ingress/egress (How to Scale Your Model style), SHARP, nccl-tests bandwidth."""
from __future__ import annotations

import math

from .core import Calc, Param, calculator
from . import units as U

OPS = ("allgather", "reducescatter", "allreduce", "alltoall", "broadcast", "reduce")

# bytes sent per rank as a multiple of S, and the nccl-tests bus-bandwidth factor
_FACTORS = {
    "allgather": ("(N-1)/N", lambda n: (n - 1) / n),
    "reducescatter": ("(N-1)/N", lambda n: (n - 1) / n),
    "allreduce": ("2(N-1)/N", lambda n: 2 * (n - 1) / n),
    "alltoall": ("(N-1)/N", lambda n: (n - 1) / n),
    "broadcast": ("1", lambda n: 1.0),
    "reduce": ("1", lambda n: 1.0),
}


@calculator(
    "collective-bytes",
    "Bytes each rank sends for a collective (bandwidth-optimal algorithm), its nccl-tests busbw factor, "
    "and the bandwidth time if a link rate is given.",
    "collectives",
    [
        Param("op", "choice", "collective", required=True, choices=OPS),
        Param("ranks", "int", "number of ranks (GPUs) N", required=True),
        Param("size", "bytes", "S = full buffer size (for all-gather: the gathered result)", required=True),
        Param("rate", "rate", "per-rank link rate, e.g. 400Gbps (optional)"),
    ],
)
def collective_bytes(op, ranks, size, rate=None):
    c = Calc("collective-bytes", f"{op} on {ranks} ranks")
    c.given("N (ranks)", ranks, "count")
    c.given("S (buffer)", size, "bytes")
    sym, f = _FACTORS[op]
    factor = f(ranks)
    c.step("Bus bandwidth factor", sym, factor, "num", work=f"N={ranks}", key="factor")
    sent = c.step("Bytes sent per rank", f"{sym} × S", factor * size, "bytes",
                  work=f"{U.fmt_num(factor)} × {U.fmt_bytes(size)}", key="bytes_per_rank")
    if op in ("allgather", "reducescatter", "allreduce", "alltoall"):
        c.step("Bytes received per rank", f"{sym} × S (symmetric)", factor * size, "bytes")
    if rate:
        c.given("link rate", rate, "rate")
        c.step("Bandwidth time (no latency term)", "bytes sent ÷ rate", sent / rate, "time",
               work=f"{U.fmt_bytes(sent)} ÷ {U.fmt_rate(rate)}", key="time")
    if op == "allreduce":
        c.note("As N grows, 2(N-1)/N approaches 2, so per-GPU bytes stop growing: 8 GPUs and 8,000 cost about the same bandwidth.")
    if op in ("broadcast", "reduce"):
        c.note("Broadcast/reduce ~S per rank assumes a pipelined ring or tree; the root's link carries S.")
    return c


@calculator(
    "alpha-beta",
    "Time to send one message with T = α + n·β (+ n·γ), the half-bandwidth point n½ = α/β, and achieved bandwidth.",
    "collectives",
    [
        Param("size", "bytes", "n = message size", required=True),
        Param("rate", "rate", "link rate (β = 1/rate)", required=True),
        Param("alpha", "time", "α = fixed latency per message", default="5us"),
        Param("gamma-rate", "rate", "reduction speed if the step sums data (γ = 1/this); omit to ignore"),
    ],
)
def alpha_beta(size, rate, alpha, gamma_rate=None):
    c = Calc("alpha-beta", "Alpha-beta message time")
    c.given("n (message)", size, "bytes")
    c.given("rate", rate, "rate")
    c.given("α", alpha, "time")
    beta = c.step("β (seconds per byte)", "β = 1 ÷ rate", 1 / rate, "num", work=f"1 ÷ {U.fmt_rate(rate)}")
    bw = c.step("Bandwidth term", "n·β", size * beta, "time", work=f"{U.fmt_bytes(size)} ÷ {U.fmt_rate(rate)}")
    t = alpha + bw
    if gamma_rate:
        g = c.step("Reduction term", "n·γ", size / gamma_rate, "time")
        t += g
        tf, tw = "α + n·β + n·γ", f"{U.fmt_time(alpha)} + {U.fmt_time(bw)} + {U.fmt_time(g)}"
    else:
        tf, tw = "α + n·β", f"{U.fmt_time(alpha)} + {U.fmt_time(bw)}"
    c.step("Total time T(n)", tf, t, "time", work=tw, key="time")
    c.step("Half-bandwidth point n½", "α ÷ β", alpha / beta, "bytes",
           work=f"{U.fmt_time(alpha)} × {U.fmt_rate(rate)}", key="n_half")
    ach = c.step("Achieved bandwidth", "n ÷ T(n)", size / t, "rate", key="achieved")
    c.step("Share of link rate", "achieved ÷ rate", ach / rate, "pct", key="efficiency")
    c.note("Messages smaller than n½ are latency-bound; that is why NCCL curves climb with size and frameworks bucket gradients.")
    return c


@calculator(
    "ring-allreduce",
    "Ring all-reduce time: 2(N-1)·α + 2(N-1)/N·S·β (+ (N-1)/N·S·γ), with the tree latency term for comparison.",
    "collectives",
    [
        Param("ranks", "int", "N ranks in the ring", required=True),
        Param("size", "bytes", "S = buffer size", required=True),
        Param("rate", "rate", "per-rank link rate", required=True),
        Param("alpha", "time", "α per step", default="5us"),
        Param("gamma-rate", "rate", "reduction speed (γ = 1/this); omit to ignore"),
    ],
)
def ring_allreduce(ranks, size, rate, alpha, gamma_rate=None):
    n = ranks
    c = Calc("ring-allreduce", f"Ring all-reduce, N = {n}")
    c.given("N", n, "count")
    c.given("S", size, "bytes")
    c.given("rate", rate, "rate")
    c.given("α", alpha, "time")
    c.assume("Reduce-scatter (N-1 steps) then all-gather (N-1 steps), each step moves one S/N chunk per rank.")
    steps = c.step("Number of steps", "2(N-1)", 2 * (n - 1), "count", work=f"2 × {n - 1}")
    c.step("Chunk size", "S ÷ N", size / n, "bytes")
    lat = c.step("Latency term", "2(N-1)·α", steps * alpha, "time", work=f"{steps} × {U.fmt_time(alpha)}", key="latency")
    sent = c.step("Bytes sent per rank", "2(N-1)/N × S", 2 * (n - 1) / n * size, "bytes")
    bw = c.step("Bandwidth term", "2(N-1)/N·S ÷ rate", sent / rate, "time",
                work=f"{U.fmt_bytes(sent)} ÷ {U.fmt_rate(rate)}", key="bandwidth")
    total = lat + bw
    if gamma_rate:
        red = c.step("Reduction term", "(N-1)/N·S·γ", (n - 1) / n * size / gamma_rate, "time")
        total += red
    c.step("Total time", "latency + bandwidth" + (" + reduction" if gamma_rate else ""), total, "time", key="time")
    dom = "latency" if lat > bw else "bandwidth"
    ratio = max(lat, bw) / max(min(lat, bw), 1e-30)
    c.step("Dominant term", f"{dom} term is larger by", ratio, "num", work="×")
    tree = c.step("Tree latency term for comparison", "≈ 2·log₂(N)·α", 2 * math.log2(n) * alpha, "time")
    if lat > 10 * tree:
        c.note("Latency dominates the ring here; NCCL would pick a tree or a hierarchical ring for this size and scale.")
    return c


@calculator(
    "nccl-bw",
    "Turn an nccl-tests result into algbw = S/t and busbw = algbw × factor, and compare with the link rate.",
    "collectives",
    [
        Param("op", "choice", "collective", required=True, choices=OPS),
        Param("ranks", "int", "N ranks", required=True),
        Param("size", "bytes", "S = buffer size reported by nccl-tests", required=True),
        Param("time", "time", "measured time t", required=True),
        Param("link-rate", "rate", "bottleneck link rate to compare with (optional)"),
    ],
)
def nccl_bw(op, ranks, size, time, link_rate=None):
    c = Calc("nccl-bw", f"nccl-tests {op}: algbw and busbw")
    c.given("N", ranks, "count")
    c.given("S", size, "bytes")
    c.given("t", time, "time")
    alg = c.step("algbw", "S ÷ t", size / time, "rate", work=f"{U.fmt_bytes(size)} ÷ {U.fmt_time(time)}", key="algbw")
    sym, f = _FACTORS[op]
    factor = f(ranks)
    bus = c.step("busbw", f"algbw × {sym}", alg * factor, "rate", work=f"algbw × {U.fmt_num(factor)}", key="busbw")
    if link_rate:
        c.given("link rate", link_rate, "rate")
        pct = c.step("busbw as share of link", "busbw ÷ link rate", bus / link_rate, "pct", key="pct_of_link")
        c.note("Healthy clusters land around 80-95% of the bottleneck link; much lower points to congestion, a bad rail or a bad cable."
               if pct >= 0.8 else "Below ~80% of the bottleneck link: look for congestion, a slow rail, or a bad cable/optic.")
    c.note("nccl-tests prints GB/s (bytes). Multiply by 8 before comparing with a port speed in Gb/s.")
    return c


@calculator(
    "hierarchical-allreduce",
    "Hierarchical all-reduce: reduce-scatter in the node, all-reduce across nodes per rail, all-gather in the node. "
    "Compares cross-node bytes and time with a flat ring over every GPU.",
    "collectives",
    [
        Param("size", "bytes", "S = buffer size per GPU", required=True),
        Param("gpus-per-node", "int", "G = GPUs per node (scale-up domain)", required=True),
        Param("nodes", "int", "M = number of nodes", required=True),
        Param("nic-rate", "rate", "per-GPU scale-out NIC rate", default="400Gbps"),
        Param("scaleup-rate", "rate", "per-GPU scale-up (NVLink) rate, one direction", default="450GB/s"),
        Param("alpha", "time", "α per network step (0 to ignore)", default="0s"),
    ],
)
def hierarchical_allreduce(size, gpus_per_node, nodes, nic_rate, scaleup_rate, alpha):
    G, M, S = gpus_per_node, nodes, size
    c = Calc("hierarchical-allreduce", f"Hierarchical all-reduce, {M} nodes × {G} GPUs")
    c.given("S", S, "bytes")
    c.given("G (GPUs per node)", G, "count")
    c.given("M (nodes)", M, "count")
    c.given("NIC rate per GPU", nic_rate, "rate")
    c.given("scale-up rate per GPU", scaleup_rate, "rate")
    c.assume("Rail-optimized: GPU i of every node shares rail i, so the cross-node step runs on G rails in parallel.")
    intra = c.step("Intra-node reduce-scatter, bytes per GPU", "(G-1)/G × S", (G - 1) / G * S, "bytes")
    t_rs = c.step("Intra-node reduce-scatter time", "(G-1)/G·S ÷ scale-up rate", intra / scaleup_rate, "time")
    shard = c.step("Slice each GPU owns after the reduce-scatter", "S ÷ G", S / G, "bytes")
    cross = c.step("Cross-node bytes per GPU (ring all-reduce of the slice over M nodes)", "2(M-1)/M × S/G",
                   2 * (M - 1) / M * shard, "bytes", work=f"2 × {M - 1}/{M} × {U.fmt_bytes(shard)}", key="cross_node_bytes")
    t_x = c.step("Cross-node time", "2(M-1)/M·S/G ÷ NIC rate" + (" + 2(M-1)·α" if alpha else ""),
                 cross / nic_rate + 2 * (M - 1) * alpha, "time", key="cross_node_time")
    t_ag = c.step("Intra-node all-gather time", "(G-1)/G·S ÷ scale-up rate", intra / scaleup_rate, "time")
    c.step("Total hierarchical time (phases in sequence)", "t_RS + t_cross + t_AG", t_rs + t_x + t_ag, "time", key="time")
    n = G * M
    flat = c.step("Flat ring over all GPUs, bytes per GPU on the NIC", "2(GM-1)/(GM) × S", 2 * (n - 1) / n * S, "bytes",
                  key="flat_bytes")
    t_flat = c.step("Flat ring time if every hop crosses the NIC", "flat bytes ÷ NIC rate" + (" + 2(GM-1)·α" if alpha else ""),
                    flat / nic_rate + 2 * (n - 1) * alpha, "time", key="flat_time")
    c.step("Network bytes saved by the hierarchy", "flat ÷ cross-node", flat / cross if cross else float("inf"), "num", work="×")
    c.note("The hierarchy cuts network bytes by about the node size G; rails keep each slice on its own leaf.")
    return c


@calculator(
    "switch-collective",
    "Bytes ingressed/egressed by the node-level switch and the top-level (spine) switch for an all-gather, "
    "reduce-scatter or all-reduce inside one scalable unit of M nodes × N GPUs, with link times and the bottleneck. "
    "This is the How to Scale Your Model 'SU AllGather' model.",
    "collectives",
    [
        Param("op", "choice", "collective", default="allgather", choices=("allgather", "reducescatter", "allreduce")),
        Param("nodes", "int", "M = nodes in the SU (1 = single node, no spine)", required=True),
        Param("gpus-per-node", "int", "N = GPUs per node", required=True),
        Param("size", "bytes", "B = total array size (the gathered result / the full reduced buffer)", required=True),
        Param("scaleup-rate", "rate", "per-GPU link to the node switch, one direction (H100 NVLink: 450GB/s)", default="450GB/s"),
        Param("scaleout-rate", "rate", "per-GPU NIC to the spine, one direction (e.g. 400Gbps)", default="400Gbps"),
    ],
)
def switch_collective(op, nodes, gpus_per_node, size, scaleup_rate, scaleout_rate):
    M, N, B = nodes, gpus_per_node, size
    c = Calc("switch-collective", f"{op} in one SU: {M} nodes × {N} GPUs")
    c.given("M (nodes)", M, "count")
    c.given("N (GPUs per node)", N, "count")
    c.given("B (array size)", B, "bytes")
    c.given("scale-up rate per GPU", scaleup_rate, "rate")
    c.given("scale-out rate per GPU", scaleout_rate, "rate")
    c.assume("Idealized switches: a switch receives each byte once and replicates it to every port that needs it "
             "(all-gather) or sums inputs before forwarding (reduce-scatter), as in How to Scale Your Model.")
    c.assume("Each node switch reaches the spine over its N NICs, so a node's spine link is N × scale-out rate.")

    def allgather(prefix=""):
        shard = c.step(f"{prefix}Shard per GPU", "B ÷ (MN)", B / (M * N), "bytes")
        a = c.step(f"{prefix}Node switch ingress from its GPUs", "N × B/(MN) = B/M", B / M, "bytes")
        b = c.step(f"{prefix}Node switch egress up to the spine", "B/M", B / M if M > 1 else 0, "bytes")
        d = c.step(f"{prefix}Node switch ingress from the spine", "B(M-1)/M", B * (M - 1) / M, "bytes")
        e = c.step(f"{prefix}Node switch egress to its GPUs (each gets all but its own shard)", "N(B - B/(MN)) = NB - B/M",
                   N * (B - shard), "bytes")
        nin = c.step(f"{prefix}Node switch total ingress", "B/M + B(M-1)/M = B", a + d, "bytes", key=(None if prefix else "node_in"))
        nout = c.step(f"{prefix}Node switch total egress", ("B/M + NB - B/M = NB" if M > 1 else "NB - B (M = 1: nothing goes to a spine)"), b + e, "bytes", key=(None if prefix else "node_out"))
        sin = c.step(f"{prefix}Spine ingress", "M × B/M = B", M * b, "bytes", key=(None if prefix else "spine_in"))
        sout = c.step(f"{prefix}Spine egress", "M × B(M-1)/M = B(M-1)", M * d, "bytes", key=(None if prefix else "spine_out"))
        # per-link times, one direction each
        t_dn = c.step(f"{prefix}Time on each GPU's scale-up downlink", "(B - B/(MN)) ÷ W_up", (B - shard) / scaleup_rate, "time")
        t_sp = c.step(f"{prefix}Time on each node's spine downlink", "B(M-1)/M ÷ (N·W_out)",
                      d / (N * scaleout_rate), "time")
        return dict(nin=nin, nout=nout, sin=sin, sout=sout, t_node=t_dn, t_spine=t_sp)

    def reducescatter(prefix=""):
        shard = c.step(f"{prefix}Shard each GPU ends with", "B ÷ (MN)", B / (M * N), "bytes")
        a = c.step(f"{prefix}Node switch ingress from its GPUs (each sends all but its own shard)", "N(B - B/(MN)) = NB - B/M",
                   N * (B - shard), "bytes")
        b = c.step(f"{prefix}Node switch egress up to the spine (partial sums owned by other nodes)", "B(M-1)/M",
                   B * (M - 1) / M, "bytes")
        d = c.step(f"{prefix}Node switch ingress from the spine (other nodes' sums for this node's slice)", "B/M",
                   B / M if M > 1 else 0, "bytes")
        e = c.step(f"{prefix}Node switch egress to its GPUs", "N × B/(MN) = B/M", B / M, "bytes")
        nin = c.step(f"{prefix}Node switch total ingress", ("NB - B/M + B/M = NB" if M > 1 else "NB - B (M = 1: nothing comes from a spine)"), a + d, "bytes", key=(None if prefix else "node_in"))
        nout = c.step(f"{prefix}Node switch total egress", "B(M-1)/M + B/M = B", b + e, "bytes", key=(None if prefix else "node_out"))
        sin = c.step(f"{prefix}Spine ingress", "M × B(M-1)/M = B(M-1)", M * b, "bytes", key=(None if prefix else "spine_in"))
        sout = c.step(f"{prefix}Spine egress", "M × B/M = B", M * d, "bytes", key=(None if prefix else "spine_out"))
        t_up = c.step(f"{prefix}Time on each GPU's scale-up uplink", "(B - B/(MN)) ÷ W_up", (B - shard) / scaleup_rate, "time")
        t_sp = c.step(f"{prefix}Time on each node's spine uplink", "B(M-1)/M ÷ (N·W_out)", b / (N * scaleout_rate), "time")
        return dict(nin=nin, nout=nout, sin=sin, sout=sout, t_node=t_up, t_spine=t_sp)

    if op == "allgather":
        r = allgather()
        parts = [r]
    elif op == "reducescatter":
        r = reducescatter()
        parts = [r]
    else:
        c.assume("All-reduce = reduce-scatter followed by all-gather; byte counts and times add.")
        r1 = reducescatter("RS: ")
        r2 = allgather("AG: ")
        parts = [r1, r2]
        r = {k: r1[k] + r2[k] for k in r1}
        c.step("Node switch total ingress (RS + AG)", ("NB + B = (N+1)B" if M > 1 else "(NB - B) + B = NB"), r["nin"], "bytes", key="node_in")
        c.step("Node switch total egress (RS + AG)", ("B + NB = (N+1)B" if M > 1 else "B + (NB - B) = NB"), r["nout"], "bytes", key="node_out")
        c.step("Spine total ingress (RS + AG)", "B(M-1) + B = BM", r["sin"], "bytes", key="spine_in")
        c.step("Spine total egress (RS + AG)", "B + B(M-1) = BM", r["sout"], "bytes", key="spine_out")

    phases = len(parts)
    t_node = sum(p["t_node"] for p in parts)
    t_spine = sum(p["t_spine"] for p in parts) if M > 1 else 0.0
    ph = f"{phases} × " if phases > 1 else ""
    c.step("Node-level time, book form (switch bytes ÷ switch bandwidth)", f"{ph}BN ÷ (N·W_up) = {ph}B ÷ W_up",
           phases * B / scaleup_rate, "time", key="t_node_book")
    if M > 1:
        c.step("Spine-level time, book form", f"{ph}B(M-1) ÷ (M·N·W_out)", t_spine, "time", key="t_spine")
        which = "spine (scale-out)" if t_spine > t_node else "node switch (scale-up)"
        c.step("Bottleneck: the busiest link sets the time", f"max(per-link times) → {which}",
               max(t_node, t_spine), "time", key="time")
    else:
        c.step("Time (single node)", "busiest scale-up link", t_node, "time", key="time")
        c.note("M = 1: a single node, so the spine carries nothing.")
    c.note("The book's W_node is the switch's aggregate bandwidth: N × per-GPU rate for the node switch, and "
           "M × (a node's scale-out rate) for the spine. Its node-level form B ÷ W_up rounds up slightly because it "
           "charges the B/M sent to the spine against NVLink; the per-link figure is exact.")
    c.note("Bandwidth only: no α (latency) term, and the levels are assumed to pipeline, so the bottleneck is a lower bound.")
    return c


@calculator(
    "sharp-allreduce",
    "In-network (SHARP / NVLS) all-reduce on one switch: switch ingress/egress and time, versus a ring.",
    "collectives",
    [
        Param("ranks", "int", "N GPUs on the switch", required=True),
        Param("size", "bytes", "B = buffer size per GPU", required=True),
        Param("rate", "rate", "per-GPU link rate, one direction", default="450GB/s"),
    ],
)
def sharp_allreduce(ranks, size, rate):
    N, B = ranks, size
    c = Calc("sharp-allreduce", f"In-switch (SHARP) all-reduce, N = {N}")
    c.given("N", N, "count")
    c.given("B", B, "bytes")
    c.given("per-GPU rate", rate, "rate")
    c.assume("The switch sums what arrives and multicasts the result; split as reduce-scatter then all-gather.")
    rs_in = c.step("RS: switch ingress (each GPU sends the N-1 chunks it does not own)", "N × B(N-1)/N = B(N-1)", B * (N - 1), "bytes")
    rs_out = c.step("RS: switch egress (each GPU gets the others' sum for its chunk)", "N × B/N = B", B, "bytes")
    ag_in = c.step("AG: switch ingress (each GPU sends its finished chunk)", "N × B/N = B", B, "bytes")
    ag_out = c.step("AG: switch egress (multicast each chunk to the other N-1 GPUs)", "N × B(N-1)/N = B(N-1)", B * (N - 1), "bytes")
    tin = c.step("Switch total ingress", "B(N-1) + B = NB", rs_in + ag_in, "bytes", key="switch_in")
    tout = c.step("Switch total egress", "B + B(N-1) = NB", rs_out + ag_out, "bytes", key="switch_out")
    per = c.step("Bytes each GPU sends (and receives)", "B(N-1)/N + B/N = B", B, "bytes", key="per_gpu")
    t = c.step("SHARP time", "B ÷ W", per / rate, "time", key="time")
    ring = c.step("Ring all-reduce bytes per GPU, for comparison", "2(N-1)/N × B", 2 * (N - 1) / N * B, "bytes")
    tr = c.step("Ring time", "2(N-1)/N·B ÷ W", ring / rate, "time", key="ring_time")
    c.step("Ideal speedup over ring", "ring ÷ SHARP = 2(N-1)/N", tr / t, "num", work="×", key="speedup")
    c.note("Ideal speedup approaches 2×; measured gains are usually smaller, so treat this as the upper bound.")
    return c
