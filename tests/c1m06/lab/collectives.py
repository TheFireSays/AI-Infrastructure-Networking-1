#!/usr/bin/env python3
"""Collectives as network algorithms: simulate them, cost them, fit them.

    python3 collectives.py ring --n 4                         # part 1: watch a ring all-reduce
    python3 collectives.py cost --n 16 --size 64MB            # part 1: every algorithm's time
    python3 collectives.py crossover --n 16                   # part 2: ring against the others
    python3 collectives.py fit data/allreduce-ring-4.txt --n 4 --algo ring   # part 3
    python3 collectives.py hier --nodes 4 --gpus 8 --size 1GB # part 4: hierarchical
    python3 collectives.py alltoall --n 16 --size 64MB        # part 4: bisection

The alpha-beta-gamma model, per rank:
    alpha  seconds to start one message (latency, software, hops)
    beta   seconds per byte on the wire   (1 / bandwidth)
    gamma  seconds per byte to reduce     (adding numbers on the GPU or CPU)

Formulas (n ranks, S bytes per rank), from Thakur, Rabenseifner and Gropp (2005):
    ring all-reduce          2(n-1) alpha + 2(n-1)/n S beta + (n-1)/n S gamma
    recursive doubling       log2(n) (alpha + S beta + S gamma)
    Rabenseifner (halving-doubling)
                             2 log2(n) alpha + 2(n-1)/n S beta + (n-1)/n S gamma
    binomial tree (reduce then broadcast)
                             2 log2(n) (alpha + S beta) + log2(n) S gamma
    reduce-scatter or all-gather (ring)
                             (n-1) alpha + (n-1)/n S beta (+ (n-1)/n S gamma to reduce)
    all-to-all (pairwise)    (n-1) alpha + (n-1)/n S beta
Standard library only.
"""

from __future__ import annotations

import argparse
import math
import re
import sys
from dataclasses import dataclass

UNITS = {"": 1, "B": 1, "KB": 1e3, "MB": 1e6, "GB": 1e9, "KIB": 2**10, "MIB": 2**20, "GIB": 2**30}


def parse_size(text: str) -> float:
    m = re.fullmatch(r"\s*([\d.eE+]+)\s*([KMG]i?B|B)?\s*", text, re.IGNORECASE)
    if not m:
        raise argparse.ArgumentTypeError(f"can't read size {text!r}; try 64MB or 1e6")
    return float(m.group(1)) * UNITS[(m.group(2) or "").upper()]


def fmt_size(x: float) -> str:
    for unit, scale in (("GB", 1e9), ("MB", 1e6), ("KB", 1e3)):
        if x >= scale:
            return f"{x / scale:.3g} {unit}"
    return f"{x:.3g} B"


def fmt_time(s: float) -> str:
    if s >= 1:
        return f"{s:,.2f} s"
    if s >= 1e-3:
        return f"{s * 1e3:,.2f} ms"
    return f"{s * 1e6:,.1f} us"


@dataclass
class Net:
    alpha: float = 5e-6      # s per message
    bw: float = 50e9         # bytes/s, one way
    gamma: float = 0.0       # s per byte reduced; 0 = reduction is free

    @property
    def beta(self) -> float:
        return 1 / self.bw


# cost models -----------------------------------------------------------------

def ring_allreduce(n, s, net):
    if n == 1:
        return 0.0
    return 2 * (n - 1) * net.alpha + 2 * (n - 1) / n * s * net.beta + (n - 1) / n * s * net.gamma


def recursive_doubling(n, s, net):
    if n == 1:
        return 0.0
    return math.ceil(math.log2(n)) * (net.alpha + s * net.beta + s * net.gamma)


def rabenseifner(n, s, net):
    if n == 1:
        return 0.0
    return (2 * math.ceil(math.log2(n)) * net.alpha + 2 * (n - 1) / n * s * net.beta
            + (n - 1) / n * s * net.gamma)


def binomial_tree(n, s, net):
    if n == 1:
        return 0.0
    k = math.ceil(math.log2(n))
    return 2 * k * (net.alpha + s * net.beta) + k * s * net.gamma


def ring_reduce_scatter(n, s, net):
    if n == 1:
        return 0.0
    return (n - 1) * net.alpha + (n - 1) / n * s * (net.beta + net.gamma)


def ring_allgather(n, s, net):
    if n == 1:
        return 0.0
    return (n - 1) * net.alpha + (n - 1) / n * s * net.beta


def pairwise_alltoall(n, s, net):
    if n == 1:
        return 0.0
    return (n - 1) * net.alpha + (n - 1) / n * s * net.beta


ALLREDUCE = {
    "ring": ring_allreduce,
    "recursive-doubling": recursive_doubling,
    "rabenseifner": rabenseifner,
    "binomial-tree": binomial_tree,
}


def best(n, s, net):
    return min(ALLREDUCE, key=lambda k: ALLREDUCE[k](n, s, net))


# ring simulation ---------------------------------------------------------------

def simulate_ring(n: int, verbose: bool = True, out=None) -> list:
    """Run a ring all-reduce on small integer vectors, chunk by chunk.

    Rank r starts with the vector [10r+1, 10r+2, ... 10r+n] (one number per
    chunk) so you can follow every addition. Returns the final vectors.
    """
    out = out or sys.stdout
    data = [[10 * r + c + 1 for c in range(n)] for r in range(n)]
    want = [sum(data[r][c] for r in range(n)) for c in range(n)]
    sent_per_rank = 0

    def show(title):
        if verbose:
            print(title, file=out)
            for r in range(n):
                print(f"  rank {r}: " + " ".join(f"{v:>4}" for v in data[r]), file=out)

    show("Start: each rank's vector, one number per chunk")
    # reduce-scatter: at step k, rank r sends chunk (r - k) mod n to rank r+1, which adds it
    for k in range(n - 1):
        msgs = [((r - k) % n, data[r][(r - k) % n]) for r in range(n)]
        for r, (c, v) in enumerate(msgs):
            data[(r + 1) % n][c] += v
        sent_per_rank += 1
        show(f"Reduce-scatter step {k + 1}: rank r sends chunk (r-{k}) mod {n} to rank r+1, which adds it")
    # now rank r owns the full sum of chunk (r + 1) mod n
    for k in range(n - 1):
        msgs = [((r + 1 - k) % n, data[r][(r + 1 - k) % n]) for r in range(n)]
        for r, (c, v) in enumerate(msgs):
            data[(r + 1) % n][c] = v
        sent_per_rank += 1
        show(f"All-gather step {k + 1}: rank r sends its finished chunk (r+1-{k}) mod {n} on")
    ok = all(row == want for row in data)
    if verbose:
        print(f"\nEvery rank has {want}: {'correct' if ok else 'WRONG'}", file=out)
        print(f"Each rank sent {sent_per_rank} chunks of 1/{n} of the vector = "
              f"2({n}-1)/{n} = {2 * (n - 1) / n:.3f} x the vector, in {2 * (n - 1)} steps",
              file=out)
    return data


# fitting -----------------------------------------------------------------------

def read_points(path: str) -> list:
    """Read 'size time_us' lines; '#' lines are skipped (OSU and mpibench.py format)."""
    pts = []
    with open(path) as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split()
            try:
                pts.append((float(parts[0]), float(parts[1]) * 1e-6))
            except (ValueError, IndexError):
                continue
    if len(pts) < 2:
        raise ValueError(f"{path}: need at least two 'size time_us' lines")
    return pts


def least_squares(pts: list, relative: bool = True) -> tuple:
    """Fit t = a + b * size. Returns (a, b, r_squared).

    With relative=True each point is weighted by 1/t^2, so the fit keeps the
    percentage error small at every size. Timing noise is roughly a fixed
    percentage, and a plain fit lets the biggest sizes drown out the small
    ones that carry alpha.
    """
    w = [1 / p[1] ** 2 if relative and p[1] > 0 else 1.0 for p in pts]
    sw = sum(w)
    mx = sum(wi * p[0] for wi, p in zip(w, pts)) / sw
    my = sum(wi * p[1] for wi, p in zip(w, pts)) / sw
    sxx = sum(wi * (p[0] - mx) ** 2 for wi, p in zip(w, pts))
    sxy = sum(wi * (p[0] - mx) * (p[1] - my) for wi, p in zip(w, pts))
    b = sxy / sxx
    a = my - b * mx
    ss_tot = sum(wi * (p[1] - my) ** 2 for wi, p in zip(w, pts))
    ss_res = sum(wi * (p[1] - a - b * p[0]) ** 2 for wi, p in zip(w, pts))
    return a, b, 1 - ss_res / ss_tot if ss_tot else 1.0


def fit(pts: list, n: int, algo: str, relative: bool = True) -> dict:
    """Turn a straight-line fit into alpha and bandwidth for an algorithm."""
    a, b, r2 = least_squares(pts, relative)
    k = math.ceil(math.log2(n)) if n > 1 else 1
    msgs, wire = {
        "ring": (2 * (n - 1), 2 * (n - 1) / n),
        "recursive-doubling": (k, k),
        "rabenseifner": (2 * k, 2 * (n - 1) / n),
        "raw": (1, 1),
    }[algo]
    return {"intercept_s": a, "slope_s_per_byte": b, "r2": r2,
            "alpha": a / msgs, "bw": wire / b if b > 0 else float("inf")}


# commands -----------------------------------------------------------------------

def net_from(a) -> Net:
    return Net(alpha=a.alpha * 1e-6, bw=a.bw * 1e9, gamma=a.gamma)


def cmd_ring(a):
    simulate_ring(a.n)


def cmd_cost(a):
    net = net_from(a)
    s = a.size
    print(f"All-reduce of {fmt_size(s)} per rank on {a.n} ranks: alpha {a.alpha:g} us, "
          f"{a.bw:g} GB/s, gamma {a.gamma:g} s/B")
    print(f"  {'algorithm':<20} {'time':>12} {'latency part':>14} {'bandwidth part':>16}")
    for name, f in ALLREDUCE.items():
        t = f(a.n, s, net)
        lat = f(a.n, 0, Net(net.alpha, net.bw, 0))
        print(f"  {name:<20} {fmt_time(t):>12} {fmt_time(lat):>14} {fmt_time(t - lat):>16}")
    print(f"\nBest: {best(a.n, s, net)}. Busbw-style rate for the ring: "
          f"{2 * (a.n - 1) / a.n * s / ring_allreduce(a.n, s, net) / 1e9:,.1f} GB/s "
          f"(the link is {a.bw:g} GB/s)")


def cmd_crossover(a):
    net = net_from(a)
    print(f"Best all-reduce by message size, {a.n} ranks, alpha {a.alpha:g} us, {a.bw:g} GB/s")
    print(f"  {'size':>10}  {'ring':>11} {'rec. doubling':>14} {'rabenseifner':>13} {'tree':>11}  best")
    s, last, cross = 8.0, None, []
    while s <= a.max:
        times = {k: f(a.n, s, net) for k, f in ALLREDUCE.items()}
        b = min(times, key=times.get)
        print(f"  {fmt_size(s):>10}  {fmt_time(times['ring']):>11} "
              f"{fmt_time(times['recursive-doubling']):>14} {fmt_time(times['rabenseifner']):>13} "
              f"{fmt_time(times['binomial-tree']):>11}  {b}")
        if last and b != last:
            cross.append((s, last, b))
        last = b
        s *= 4
    x = ring_vs_rd_crossover(a.n, net)
    print(f"\nRing beats recursive doubling above about {fmt_size(x)}" if x else "")
    for s, was, now in cross:
        print(f"  around {fmt_size(s)}: {was} gives way to {now}")


def ring_vs_rd_crossover(n, net):
    """Size where ring and recursive doubling take the same time (gamma ignored)."""
    if n <= 2:
        return None
    k = math.ceil(math.log2(n))
    # 2(n-1)a + 2(n-1)/n S b = k a + k S b  ->  S = (2(n-1) - k) a / ((k - 2(n-1)/n) b)
    denom = (k - 2 * (n - 1) / n) * net.beta
    return (2 * (n - 1) - k) * net.alpha / denom if denom > 0 else None


def cmd_fit(a):
    pts = read_points(a.file)
    r = fit(pts, a.n, a.algo, not a.plain)
    print(f"{a.file}: {len(pts)} points, {fmt_size(pts[0][0])} to {fmt_size(pts[-1][0])}")
    how = "plain" if a.plain else "weighted by 1/t^2"
    print(f"  straight line ({how}): t = {r['intercept_s'] * 1e6:,.1f} us + size x "
          f"{r['slope_s_per_byte'] * 1e9:.4f} ns/B   (R^2 = {r['r2']:.4f})")
    print(f"  as a {a.algo} all-reduce on {a.n} ranks:")
    print(f"    alpha     = {r['alpha'] * 1e6:,.1f} us per message")
    print(f"    bandwidth = {r['bw'] / 1e9:,.3f} GB/s ({r['bw'] * 8 / 1e9:,.2f} Gb/s) per link")
    if a.show:
        print(f"\n  {'size':>10} {'measured':>12} {'model':>12}")
        for s, t in pts:
            print(f"  {fmt_size(s):>10} {fmt_time(t):>12} "
                  f"{fmt_time(r['intercept_s'] + r['slope_s_per_byte'] * s):>12}")


def hierarchy(nodes, gpus, s, inter, intra):
    """Times for three ways to all-reduce across nodes of several GPUs."""
    n = nodes * gpus
    single = ring_allreduce(n, s, inter)                       # one ring, one NIC per node
    multi = (2 * (n - 1) * inter.alpha                          # one ring per NIC, S/gpus each
             + 2 * (n - 1) / n * (s / gpus) * inter.beta)
    rs = ring_reduce_scatter(gpus, s, intra)
    ar = ring_allreduce(nodes, s / gpus, inter)
    ag = ring_allgather(gpus, s, intra)
    return {"single": single, "multi": multi, "rs": rs, "ar": ar, "ag": ag,
            "hier": rs + ar + ag}


def cmd_hier(a):
    inter = Net(alpha=a.alpha * 1e-6, bw=a.bw * 1e9)
    intra = Net(alpha=a.intra_alpha * 1e-6, bw=a.intra_bw * 1e9)
    n, s, g = a.nodes * a.gpus, a.size, a.gpus
    h = hierarchy(a.nodes, g, s, inter, intra)
    w = 58
    print(f"All-reduce of {fmt_size(s)} on {a.nodes} nodes x {g} GPUs, "
          f"one {a.bw:g} GB/s NIC per GPU, {a.intra_bw:g} GB/s scale-up")
    print("  A. one ring through all GPUs, one NIC per node used".ljust(w) + f"{fmt_time(h['single']):>12}")
    print(f"  B. {g} ring{'s' if g > 1 else ''}, one through each NIC (NCCL's usual)".ljust(w) + f"{fmt_time(h['multi']):>12}")
    print("  C. hierarchical:")
    print("     1. reduce-scatter inside each node (scale-up)".ljust(w) + f"{fmt_time(h['rs']):>12}")
    print(f"     2. all-reduce of {fmt_size(s / g)} across nodes, {g} at once".ljust(w)
          + f"{fmt_time(h['ar']):>12}")
    print("     3. all-gather inside each node (scale-up)".ljust(w) + f"{fmt_time(h['ag']):>12}")
    print("     total".ljust(w) + f"{fmt_time(h['hier']):>12}")
    print(f"\nBytes each NIC sends: A {fmt_size(2 * (n - 1) / n * s)}, "
          f"B {fmt_size(2 * (n - 1) / n * s / g)}, C {fmt_size(2 * (a.nodes - 1) / a.nodes * s / g)}."
          f" Steps across the slow network: A and B {2 * (n - 1)}, C {2 * (a.nodes - 1)}.")
    if a.sharp:
        sharp = 2 * inter.alpha + s / g * inter.beta
        print(f"With in-network reduction (the switch adds; each NIC sends its {fmt_size(s / g)} "
              f"up once and gets the sum back once), step 2 is about {fmt_time(sharp)}, "
              f"total {fmt_time(h['rs'] + sharp + h['ag'])}.")


def cmd_alltoall(a):
    net = net_from(a)
    n, s = a.n, a.size
    t = pairwise_alltoall(n, s, net)
    cross = n / 2 * s / 2                    # each rank in one half sends half its data to the other half
    print(f"All-to-all, {a.n} ranks, {fmt_size(s)} per rank ({fmt_size(s / n)} to each rank)")
    print(f"  pairwise exchange: {n - 1} rounds, {fmt_time(t)} at full per-rank bandwidth")
    print(f"  bytes crossing the middle of the fabric, each way: {fmt_size(cross)}"
          f" = half of all the data")
    for ratio in (1.0, 0.5, 0.25):
        bisect_bw = ratio * n / 2 * net.bw
        floor = cross / bisect_bw
        print(f"  bisection at {ratio:.0%} of full ({bisect_bw / 1e9:,.0f} GB/s each way):"
              f" at least {fmt_time(floor)}")
    print("\nAn all-reduce on a ring only ever uses neighbor links; an all-to-all needs "
          "the whole bisection. Oversubscribe the core and all-to-all slows first.")


def build_parser():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = ap.add_subparsers(dest="cmd", required=True)

    def netargs(p, alpha=5.0, bw=50.0):
        p.add_argument("--alpha", type=float, default=alpha, help="microseconds per message")
        p.add_argument("--bw", type=float, default=bw, help="GB/s per link, one way")
        p.add_argument("--gamma", type=float, default=0.0, help="seconds per byte reduced")

    p = sub.add_parser("ring", help="step through a ring all-reduce")
    p.add_argument("--n", type=int, default=4)
    p.set_defaults(fn=cmd_ring)

    p = sub.add_parser("cost", help="time every all-reduce algorithm for one size")
    p.add_argument("--n", type=int, default=16)
    p.add_argument("--size", type=parse_size, default=parse_size("64MB"))
    netargs(p)
    p.set_defaults(fn=cmd_cost)

    p = sub.add_parser("crossover", help="best algorithm by message size")
    p.add_argument("--n", type=int, default=16)
    p.add_argument("--max", type=parse_size, default=parse_size("1GB"))
    netargs(p)
    p.set_defaults(fn=cmd_crossover)

    p = sub.add_parser("fit", help="fit alpha and bandwidth to measured times")
    p.add_argument("file")
    p.add_argument("--n", type=int, required=True, help="ranks in the measurement")
    p.add_argument("--algo", choices=["ring", "recursive-doubling", "rabenseifner", "raw"],
                   default="ring")
    p.add_argument("--show", action="store_true", help="print measured against model")
    p.add_argument("--plain", action="store_true",
                   help="ordinary least squares (default weights each point by 1/t^2)")
    p.set_defaults(fn=cmd_fit)

    p = sub.add_parser("hier", help="hierarchical all-reduce against a flat ring")
    p.add_argument("--nodes", type=int, default=4)
    p.add_argument("--gpus", type=int, default=8)
    p.add_argument("--size", type=parse_size, default=parse_size("1GB"))
    p.add_argument("--alpha", type=float, default=15.0, help="us per message across nodes")
    p.add_argument("--bw", type=float, default=50.0, help="GB/s per NIC")
    p.add_argument("--intra-alpha", type=float, default=5.0)
    p.add_argument("--intra-bw", type=float, default=450.0)
    p.add_argument("--sharp", action="store_true", help="also show in-network reduction")
    p.set_defaults(fn=cmd_hier)

    p = sub.add_parser("alltoall", help="all-to-all time and bisection")
    p.add_argument("--n", type=int, default=16)
    p.add_argument("--size", type=parse_size, default=parse_size("64MB"))
    netargs(p)
    p.set_defaults(fn=cmd_alltoall)
    return ap


def main(argv=None) -> int:
    a = build_parser().parse_args(argv)
    try:
        a.fn(a)
    except (ValueError, OSError) as e:
        print(f"error: {e}")
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
