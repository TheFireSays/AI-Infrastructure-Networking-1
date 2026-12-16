"""Queueing, incast, ECN, PFC, RoCE efficiency, BDP and latency budgets (Math addendum B10-B15)."""
from __future__ import annotations

from .core import Calc, Param, calculator
from . import units as U


@calculator(
    "mm1",
    "M/M/1 queue on a port: service rate, utilization, average queue L = ρ/(1-ρ), time in system W = 1/(μ-λ).",
    "transport",
    [
        Param("rate", "rate", "port line rate", default="400Gbps"),
        Param("packet", "bytes", "packet size", default="4KiB"),
        Param("load", "pct", "utilization ρ, e.g. 90%", required=True),
    ],
)
def mm1(rate, packet, load):
    c = Calc("mm1", "M/M/1 port queue")
    c.given("rate", rate, "rate")
    c.given("packet", packet, "bytes")
    c.given("ρ", load, "pct")
    if load >= 1:
        raise ValueError("load must be below 100% for a stable queue")
    mu = c.step("Service rate μ", "rate ÷ packet size", rate / packet, "per_s", work="packets per second")
    c.step("Service time per packet", "1 ÷ μ", 1 / mu, "time")
    lam = c.step("Arrival rate λ", "ρ × μ", load * mu, "per_s")
    L = c.step("Average packets in system L", "ρ ÷ (1 - ρ)", load / (1 - load), "num", key="L")
    W = c.step("Average time in system W", "1 ÷ (μ - λ)", 1 / (mu - lam), "time", key="W")
    c.step("Little's law check", "L = λ × W", lam * W, "num")
    c.step("Average queue in bytes", "L × packet", L * packet, "bytes", key="queue_bytes")
    c.note("M/M/1 builds intuition; real AI traffic is burstier, so use it for trends, not sign-off.")
    return c


@calculator(
    "tail-prob",
    "Chance at least one of many flows hits a slow path: 1 - (1 - p)^flows.",
    "transport",
    [
        Param("flows", "int", "number of flows in the collective", required=True),
        Param("p", "pct", "chance one flow is slow, e.g. 1%", required=True),
    ],
)
def tail_prob(flows, p):
    c = Calc("tail-prob", "Tail at scale")
    c.given("flows", flows, "count")
    c.given("p", p, "pct")
    c.step("Chance all flows are fast", "(1 - p)^flows", (1 - p) ** flows, "pct")
    c.step("Chance at least one is slow", "1 - (1 - p)^flows", 1 - (1 - p) ** flows, "pct", key="p_any")
    return c


@calculator(
    "incast",
    "N senders at line rate into one port: queue growth, peak queue, time to fill a buffer, and drain time.",
    "transport",
    [
        Param("senders", "int", "fan-in N", required=True),
        Param("size", "bytes", "bytes each sender sends", required=True),
        Param("rate", "rate", "line rate (senders and the egress port)", default="400Gbps"),
        Param("buffer", "bytes", "per-port buffer allowance (optional)"),
    ],
)
def incast(senders, size, rate, buffer=None):
    N = senders
    c = Calc("incast", f"{N}:1 incast")
    c.given("N", N, "count")
    c.given("bytes per sender", size, "bytes")
    c.given("rate", rate, "rate")
    burst = c.step("Burst duration", "bytes ÷ rate", size / rate, "time")
    g = c.step("Queue growth rate", "(N - 1) × rate", (N - 1) * rate, "rate")
    q = c.step("Peak queue (must be queued, paused or dropped)", "(N - 1) × bytes", (N - 1) * size, "bytes", key="peak")
    c.step("Drain time after the burst", "peak ÷ rate", q / rate, "time", key="drain")
    c.step("Total time to deliver everything", "N × bytes ÷ rate", N * size / rate, "time")
    if buffer:
        c.given("buffer", buffer, "bytes")
        c.step("Time to fill the buffer", "buffer ÷ growth rate", buffer / g, "time", key="fill")
    c.note("This is why AI fabrics use ECN early, PFC as a backstop, and collective schedules that avoid many-to-one.")
    return c


@calculator(
    "ecn",
    "RED/ECN marking probability at queue depth q, and the Kmin rule of thumb (rate × feedback delay).",
    "transport",
    [
        Param("kmin", "bytes", "Kmin", default="100KB"),
        Param("kmax", "bytes", "Kmax", default="400KB"),
        Param("pmax", "pct", "Pmax", default="20%"),
        Param("queue", "bytes", "queue depth q (optional)"),
        Param("rate", "rate", "port rate for the Kmin rule", default="400Gbps"),
        Param("feedback-delay", "time", "time from mark to sender slowing", default="2us"),
    ],
)
def ecn(kmin, kmax, pmax, queue, rate, feedback_delay):
    c = Calc("ecn", "ECN marking")
    c.given("Kmin", kmin, "bytes")
    c.given("Kmax", kmax, "bytes")
    c.given("Pmax", pmax, "pct")
    if queue is not None:
        c.given("q", queue, "bytes")
        if queue < kmin:
            p = 0.0
        elif queue > kmax:
            p = 1.0
        else:
            p = pmax * (queue - kmin) / (kmax - kmin)
        c.step("Marking probability", "Pmax × (q - Kmin) ÷ (Kmax - Kmin) (0 below Kmin, 1 above Kmax)", p, "pct", key="p")
    c.step("Suggested Kmin", "rate × feedback delay", rate * feedback_delay, "bytes",
           work=f"{U.fmt_rate(rate)} × {U.fmt_time(feedback_delay)}", key="kmin_rule")
    c.note("DCQCN on each CNP: rate ← rate × (1 - α/2), α ← (1 - g)α + g. Vendor defaults first, then tune in the lab.")
    return c


@calculator(
    "pfc-headroom",
    "PFC headroom per port per lossless class ≈ 2·(cable delay × rate) + 2·MTU + response delays × rate.",
    "transport",
    [
        Param("length", "length", "cable length", default="100m"),
        Param("rate", "rate", "port rate", default="400Gbps"),
        Param("mtu", "bytes", "frame size incl. headers", default="4.2KB"),
        Param("response-delay", "time", "switch + PHY reaction time (vendor figure; 0 to omit)", default="0s"),
        Param("ports", "int", "ports on the switch", default=64),
        Param("classes", "int", "lossless classes", default=1),
        Param("ns-per-m", "float", "propagation ns per meter", default=5.0),
    ],
)
def pfc_headroom(length, rate, mtu, response_delay, ports, classes, ns_per_m):
    c = Calc("pfc-headroom", "PFC headroom")
    c.given("length", length, "length")
    c.given("rate", rate, "rate")
    c.given("MTU", mtu, "bytes")
    d = c.step("One-way cable delay", f"meters × {ns_per_m:g} ns", length * ns_per_m * 1e-9, "time")
    wire = c.step("Bytes in flight on the round trip", "2 × delay × rate", 2 * d * rate, "bytes")
    m = c.step("Frames already being sent at each end", "2 × MTU", 2 * mtu, "bytes")
    r = c.step("Response delays", "delay × rate", response_delay * rate, "bytes")
    h = c.step("Headroom per port per class", "wire + MTU + response", wire + m + r, "bytes", key="per_port")
    c.step("Buffer reserved switch-wide", "headroom × ports × classes", h * ports * classes, "bytes", key="total")
    if response_delay == 0:
        c.note("Response delays omitted; add the vendor's figure before using this in a design.")
    return c


@calculator(
    "roce-efficiency",
    "RoCEv2 payload efficiency (82 B per packet on the wire) and rough go-back-N goodput 1/(1 + p·W).",
    "transport",
    [
        Param("payload", "bytes", "RDMA payload per packet", default="4096B"),
        Param("rate", "rate", "port rate", default="400Gbps"),
        Param("loss", "pct", "packet loss rate (optional), e.g. 0.1%"),
        Param("window", "int", "packets in flight W for go-back-N", default=100),
        Param("ip", "choice", "IP version", default="ipv4", choices=("ipv4", "ipv6")),
    ],
)
def roce_efficiency(payload, rate, loss, window, ip):
    c = Calc("roce-efficiency", "RoCEv2 efficiency")
    c.given("payload", payload, "bytes")
    c.given("rate", rate, "rate")
    iph = 20 if ip == "ipv4" else 40
    oh = c.step("Per-packet overhead", f"Eth 14 + IP {iph} + UDP 8 + BTH 12 + ICRC 4 + FCS 4 + preamble/IFG 20",
                14 + iph + 8 + 12 + 4 + 4 + 20, "bytes")
    eff = c.step("Efficiency", "payload ÷ (payload + overhead)", payload / (payload + oh), "pct", key="efficiency")
    c.step("RDMA payload rate", "rate × efficiency", rate * eff, "rate", key="goodput_rate")
    if loss:
        c.given("loss", loss, "pct")
        c.given("W", window, "count")
        gb = c.step("Go-back-N goodput share", "1 ÷ (1 + p × W)", 1 / (1 + loss * window), "pct", key="gbn")
        c.step("Payload rate after loss", "payload rate × goodput share", rate * eff * gb, "rate")
    return c


@calculator(
    "bdp",
    "Bandwidth-delay product = rate × RTT: bytes that must be in flight to keep the link full.",
    "transport",
    [
        Param("rate", "rate", "link rate", required=True),
        Param("rtt", "time", "round-trip time", required=True),
    ],
)
def bdp(rate, rtt):
    c = Calc("bdp", "Bandwidth-delay product")
    c.given("rate", rate, "rate")
    c.given("RTT", rtt, "time")
    c.step("BDP", "rate × RTT", rate * rtt, "bytes", work=f"{U.fmt_rate(rate)} × {U.fmt_time(rtt)}", key="bdp")
    return c


@calculator(
    "latency-budget",
    "One-way latency ≈ 2 × NIC + hops × switch latency + serialization (once, cut-through) + links × meters × 5 ns.",
    "transport",
    [
        Param("nic", "time", "time through one NIC", default="1us"),
        Param("hops", "int", "switch hops", default=3),
        Param("switch-latency", "time", "per switch hop", default="700ns"),
        Param("links", "int", "cable segments", default=4),
        Param("link-length", "length", "meters per segment", default="30m"),
        Param("packet", "bytes", "packet size", default="4096B"),
        Param("rate", "rate", "line rate", default="400Gbps"),
        Param("store-and-forward", "choice", "yes = pay serialization per hop", default="no", choices=("yes", "no")),
    ],
)
def latency_budget(nic, hops, switch_latency, links, link_length, packet, rate, store_and_forward):
    c = Calc("latency-budget", "One-way latency budget")
    a = c.step("NIC traversals", "2 × NIC", 2 * nic, "time")
    b = c.step("Switch hops", "hops × switch latency", hops * switch_latency, "time", work=f"{hops} × {U.fmt_time(switch_latency)}")
    p = c.step("Propagation", "links × meters × 5 ns", links * link_length * 5e-9, "time")
    times = (hops + 1) if store_and_forward == "yes" else 1
    s = c.step("Serialization", ("(hops + 1)" if times > 1 else "1") + " × packet × 8 ÷ rate", times * packet / rate, "time")
    c.step("Total one-way", "sum", a + b + p + s, "time", key="total")
    c.note("This total is a bottom-up estimate of α in the alpha-beta model; software launch overhead comes on top.")
    return c
