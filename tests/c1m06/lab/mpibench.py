#!/usr/bin/env python3
"""Time MPI_Allreduce over a range of message sizes, like osu_allreduce.

    mpirun -np 4 python3 mpibench.py                  # all-reduce, 8 B to 4 MiB
    mpirun -np 4 python3 mpibench.py --op alltoall
    mpirun -np 4 python3 mpibench.py --max 16MB --iters 50 > results.txt

Prints '# Size  Avg Latency(us)' then one line per size, the same layout as
the OSU micro-benchmarks, so collectives.py fit reads either. Size is the
bytes per rank. Needs mpi4py (Ubuntu: sudo apt install python3-mpi4py).
"""

import argparse
import array
import sys

from mpi4py import MPI

sys.path.insert(0, __file__.rsplit("/", 1)[0] if "/" in __file__ else ".")
from collectives import parse_size  # noqa: E402


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--op", choices=["allreduce", "alltoall"], default="allreduce")
    ap.add_argument("--min", type=parse_size, default=parse_size("8B"))
    ap.add_argument("--max", type=parse_size, default=parse_size("4MiB"))
    ap.add_argument("--iters", type=int, default=100)
    ap.add_argument("--warmup", type=int, default=10)
    a = ap.parse_args()

    comm = MPI.COMM_WORLD
    rank, n = comm.Get_rank(), comm.Get_size()
    if rank == 0:
        print(f"# mpibench {a.op}, {n} ranks, {a.iters} iterations per size")
        print("# Size       Avg Latency(us)")
    size = int(a.min)
    last = 0
    while size <= a.max:
        count = max(1, size // 4)                    # float32 elements
        if a.op == "alltoall":
            count = max(n, count - count % n)
        if count == last:                            # all-to-all rounds small sizes up to n
            size *= 2
            continue
        last = count
        send = array.array("f", [1.0]) * count
        recv = array.array("f", [0.0]) * count
        for i in range(a.warmup + a.iters):
            if i == a.warmup:
                comm.Barrier()
                t0 = MPI.Wtime()
            if a.op == "allreduce":
                comm.Allreduce([send, MPI.FLOAT], [recv, MPI.FLOAT], op=MPI.SUM)
            else:
                comm.Alltoall([send, MPI.FLOAT], [recv, MPI.FLOAT])
        local = (MPI.Wtime() - t0) / a.iters
        avg = comm.reduce(local, op=MPI.SUM, root=0)
        if rank == 0:
            print(f"{count * 4:<12d} {avg / n * 1e6:>14.2f}")
            sys.stdout.flush()
        size *= 2
    if a.op == "allreduce":
        out = array.array("f", [0.0])
        comm.Allreduce([array.array("f", [1.0]), MPI.FLOAT], [out, MPI.FLOAT], op=MPI.SUM)
        assert out[0] == n, "all-reduce gave the wrong sum"


if __name__ == "__main__":
    main()
