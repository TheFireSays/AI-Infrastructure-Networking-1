#!/usr/bin/env python3
"""Make the sample measurements in this folder.

They stand in for what Part 3 measures in containers with tc netem adding
100 us of delay and a 1 Gb/s rate limit: a 4-rank all-reduce, once forced
to the ring algorithm and once to recursive doubling. Known answers:
alpha 130 us per message, 0.118 GB/s per link, with 3% noise.

    python3 data/make_samples.py
"""

import os
import random

ALPHA, BW, N = 130e-6, 0.118e9, 4
HERE = os.path.dirname(os.path.abspath(__file__))


def write(name, model):
    rng = random.Random(42)
    with open(os.path.join(HERE, name), "w") as f:
        f.write(f"# sample: {N} ranks, tc netem delay 100us rate 1gbit (synthetic, see make_samples.py)\n")
        f.write("# Size       Avg Latency(us)\n")
        size = 8
        while size <= 4 * 2**20:
            t = model(size) * (1 + rng.uniform(-0.03, 0.03))
            f.write(f"{size:<12d} {t * 1e6:>14.2f}\n")
            size *= 2


write("allreduce-ring-4.txt", lambda s: 2 * (N - 1) * ALPHA + 2 * (N - 1) / N * s / BW)
write("allreduce-rd-4.txt", lambda s: 2 * (ALPHA + s / BW))
