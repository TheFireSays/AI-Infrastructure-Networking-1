# Lab 6: Collectives as network algorithms

Course 1, module 6. Needs: *Laptop* for Parts 1 to 3a, *Docker* for Part 3b. Optional *GPU demo*. About 6 hours with the readings; the lab itself is about 2.5 hours.

| Part | Goes with | Video | What you do |
| --- | --- | --- | --- |
| 1 | 6.2 Ring all-reduce | 10 min | Step through a ring all-reduce and cost it |
| 2 | 6.3 Trees, 6.5 Hierarchical, 6.6 All-to-all | 12 min | Find where the best algorithm changes, compare hierarchies, and cost an all-to-all against the bisection |
| 3 | 6.4 Alpha-beta-gamma | 15 min in two videos | Measure all-reduce with MPI, first on one machine, then in four containers with `tc netem`, and fit alpha and beta |
| GPU demo | 6.2, 6.4 | 8 min, optional | Run nccl-tests on a rented 8-GPU server and read its bus bandwidth |

```bash
cd ~/accelerator-networking/course/c1-ai-networking-for-network-engineers/m06-collectives/lab
python3 -m unittest discover -s tests      # 10 tests
python3 collectives.py --help
```

| File | What it is |
| --- | --- |
| `collectives.py` | Simulates a ring all-reduce, costs every algorithm with alpha-beta-gamma, fits measurements, compares hierarchies, costs all-to-all |
| `mpibench.py` | Times MPI all-reduce or all-to-all from 8 B to 4 MiB with mpi4py; prints the same two columns as the OSU micro-benchmarks |
| `data/` | Sample measurements made by `data/make_samples.py` with known answers, and where your own results land |
| `docker/` | A four-node MPI "cluster" in containers, and `run.sh` to shape the links and run the benchmarks |

Network settings are flags on every command: `--alpha` in µs (default 5), `--bw` in GB/s (default 50), `--gamma` in seconds per byte (default 0). Sizes take `8KB`, `64MB` or `4MiB`; KB and MB are powers of ten, KiB and MiB powers of two.

## Part 1: Model the ring

**Works.**

```bash
python3 collectives.py ring --n 4
```

```text
Start: each rank's vector, one number per chunk
  rank 0:    1    2    3    4
  rank 1:   11   12   13   14
  rank 2:   21   22   23   24
  rank 3:   31   32   33   34
Reduce-scatter step 1: rank r sends chunk (r-0) mod 4 to rank r+1, which adds it
  rank 0:    1    2    3   38
...
Every rank has [64, 68, 72, 76]: correct
Each rank sent 6 chunks of 1/4 of the vector = 2(4-1)/4 = 1.500 x the vector, in 6 steps
```

Follow chunk 3 (the last column) through the three reduce-scatter steps with a pencil. Which rank holds its full sum at the end of the reduce-scatter, and which rank's message completes it?

**Interoperates.** Cost a 64 MB all-reduce on 16 GPUs:

```bash
python3 collectives.py cost --n 16 --size 64MB
```

```text
All-reduce of 64 MB per rank on 16 ranks: alpha 5 us, 50 GB/s, gamma 0 s/B
  algorithm                    time   latency part   bandwidth part
  ring                      2.55 ms       150.0 us          2.40 ms
  recursive-doubling        5.14 ms        20.0 us          5.12 ms
  rabenseifner              2.44 ms        40.0 us          2.40 ms
  binomial-tree            10.28 ms        40.0 us         10.24 ms

Best: rabenseifner. Busbw-style rate for the ring: 47.1 GB/s (the link is 50 GB/s)
```

The busbw line is what nccl-tests would print for this ring (module 7): algorithm bandwidth times 2(n − 1)/n. Why is it a little under 50 GB/s?

**Optimizes.** Rerun with `--n 64`, then `--n 256`. Write down the ring's latency part and bandwidth part each time. Which part changes, and why doesn't the other?

**Breaks.** Run `cost --n 1024 --size 8KB`. The ring spends 10 ms on alpha to move 8 KB. Add `--gamma 1e-10` (0.1 ns per byte to add, a CPU summing at about 10 GB/s) to the 64 MB case on 16 ranks: by how much does each algorithm slow down, and why does recursive doubling suffer most?

## Part 2: Find the crossover

**Works.**

```bash
python3 collectives.py crossover --n 16
```

```text
Best all-reduce by message size, 16 ranks, alpha 5 us, 50 GB/s
        size         ring  rec. doubling  rabenseifner        tree  best
         8 B     150.0 us        20.0 us       40.0 us     40.0 us  recursive-doubling
...
      131 KB     154.9 us        30.5 us       44.9 us     61.0 us  recursive-doubling
      524 KB     169.7 us        61.9 us       59.7 us    123.9 us  rabenseifner
...
Ring beats recursive doubling above about 3.06 MB
  around 524 KB: recursive-doubling gives way to rabenseifner
```

Check the 3.06 MB with the formula in 6.3.

**Interoperates.** Compare three ways to all-reduce across four servers of eight GPUs:

```bash
python3 collectives.py hier --nodes 4 --gpus 8 --size 1GB --sharp
python3 collectives.py hier --nodes 4 --gpus 8 --size 1MB
```

```text
All-reduce of 1 GB on 4 nodes x 8 GPUs, one 50 GB/s NIC per GPU, 450 GB/s scale-up
  A. one ring through all GPUs, one NIC per node used         39.68 ms
  B. 8 rings, one through each NIC (NCCL's usual)              5.77 ms
  C. hierarchical:
     1. reduce-scatter inside each node (scale-up)             1.98 ms
     2. all-reduce of 125 MB across nodes, 8 at once           3.84 ms
     3. all-gather inside each node (scale-up)                 1.98 ms
     total                                                     7.80 ms
```

At 1 MB, A and B take about 950 µs and C takes 168 µs. Find the size where B and C are equal (try 64MB, 256MB, 512MB).

**Optimizes.** Keep 32 GPUs but change the shape: `--nodes 8 --gpus 4`, then `--nodes 32 --gpus 1`. What happens to C when there's nothing inside a node to reduce over? Then try `--nodes 64 --gpus 8 --size 16MB`: at that scale, which wins?

**Breaks.** Cost an all-to-all at three oversubscription ratios:

```bash
python3 collectives.py alltoall --n 16 --size 64MB
```

```text
All-to-all, 16 ranks, 64 MB per rank (4 MB to each rank)
  pairwise exchange: 15 rounds, 1.27 ms at full per-rank bandwidth
  bytes crossing the middle of the fabric, each way: 256 MB = half of all the data
  bisection at 100% of full (400 GB/s each way): at least 640.0 us
  bisection at 50% of full (200 GB/s each way): at least 1.28 ms
  bisection at 25% of full (100 GB/s each way): at least 2.56 ms
```

At which ratio does the fabric's middle, not the GPUs' NICs, start to set the time? Now picture a ring all-reduce of the same 64 MB on the same fabric, with the ring laid out so only two of its links cross the middle: how much does the 4:1 core slow it?

## Part 3: Measure and fit alpha and beta

### 3a. Fit the samples, then measure on one machine (*Laptop*)

Start with the sample files. They were made with alpha 130 µs and 0.118 GB/s, plus 3% noise, so you know the answer:

```bash
python3 collectives.py fit data/allreduce-ring-4.txt --n 4
python3 collectives.py fit data/allreduce-rd-4.txt --n 4 --algo recursive-doubling
```

```text
data/allreduce-ring-4.txt: 20 points, 8 B to 4.19 MB
  straight line (weighted by 1/t^2): t = 773.6 us + size x 12.6427 ns/B   (R^2 = 0.9988)
  as a ring all-reduce on 4 ranks:
    alpha     = 128.9 us per message
    bandwidth = 0.119 GB/s (0.95 Gb/s) per link
```

Add `--plain` to both and see alpha move. Add `--show` to see measured against fitted at every size.

Now install MPI and measure four ranks inside your codespace. The `python3-mpi4py` package is built for the system Python, `/usr/bin/python3`, and the codespace's plain `python3` is a separate install that can't see it, so name the system one:

```bash
sudo apt-get update && sudo apt-get install -y openmpi-bin python3-mpi4py
mpirun --oversubscribe -np 4 /usr/bin/python3 mpibench.py | tee data/mine-local-4.txt
python3 collectives.py fit data/mine-local-4.txt --n 4 --show
```

`--oversubscribe` lets four ranks share the codespace's two CPUs. The four ranks talk through shared memory, not a network, so expect a tiny alpha (a few µs or less), a high bandwidth, and a poor straight line: caches and memory copies don't follow alpha-beta. That's the point of 3b.

### 3b. Four nodes in containers with `tc netem` (*Docker*)

> This part hasn't been run end to end yet. It's the first thing to try in this lab; log anything that doesn't match in `NOTES.md`.

Your codespace has Docker, and its kernel has `tc netem`, which the fabric labs also use. Check the compose plugin with `docker compose version` before you start.

```bash
cd docker
docker compose up -d --build     # four containers, node1 to node4, on one bridge network
./run.sh bench auto              # baseline: OpenMPI chooses, no shaping
./run.sh shape 100us 1gbit       # every node's eth0: 100 us delay, 1 Gb/s
./run.sh bench ring              # forced ring          -> ../data/mine-allreduce-ring-4.txt
./run.sh bench rd                # recursive doubling   -> ../data/mine-allreduce-rd-4.txt
./run.sh bench rabenseifner
./run.sh alltoall
./run.sh unshape
cd .. && python3 collectives.py fit data/mine-allreduce-ring-4.txt --n 4 --show
```

`run.sh` runs `mpirun` in node1, which starts the other ranks over ssh, with `--mca btl tcp,self` so all traffic goes over eth0 and through netem. It forces the algorithm with OpenMPI's `coll_tuned_allreduce_algorithm`: 3 is recursive doubling, 4 ring, 6 Rabenseifner. Larger sizes at 1 Gb/s take a while; set `MAX=1MiB` in front of `./run.sh` to stop earlier.

**Works.** Fit the ring file. You should see alpha a little above 100 µs and bandwidth a little under 1 Gb/s. Write down what you get, and where the extra alpha comes from.

**Interoperates.** Fit the recursive-doubling file with `--algo recursive-doubling` and the Rabenseifner file with `--algo rabenseifner`. Do all three give about the same alpha and bandwidth? They should: it's the same network. Then plug your alpha and bandwidth into `crossover --n 4 --alpha ... --bw ...` and check the predicted crossover against where your ring and recursive-doubling files cross.

**Optimizes.** Look at the `auto` baseline file. Which algorithm did OpenMPI pick at each size? (Compare its times with your forced runs.) Does OpenMPI's choice match the model's?

**Breaks.** Shape again with `./run.sh shape 1ms 1gbit` and rerun the ring. Alpha should jump by about 900 µs. Now the crossover moves: predict where, then measure. Finally, `./run.sh shape 100us 100mbit` and run the all-to-all: compare it with an all-reduce of the same size.

When you're done: `docker compose down`.

## Optional GPU demo: nccl-tests

> Not run in building this course; needs a rented 8-GPU server with CUDA and NCCL installed.

```bash
git clone https://github.com/NVIDIA/nccl-tests.git && cd nccl-tests
make
./build/all_reduce_perf -b 8 -e 1G -f 2 -g 8
```

Read the `busbw` column at the largest sizes and compare it with the NVLink bandwidth the server's spec gives. Then fit the `time` column (microseconds, in-place or out-of-place) with `collectives.py fit` using `--algo ring --n 8`: that's NCCL's NVLink alpha and bandwidth. Module 7 reads the same output in depth.

## What to hand in to yourself

- Your alpha and bandwidth for the shaped containers, from three algorithms, and the predicted and measured crossover.
- A sketch of A, B and C from Part 2 with the sizes where each wins.
- One sentence on why an all-to-all is a bisection test and an all-reduce isn't.

## How the tool counts

- **Model:** a message of S bytes costs alpha + S / bandwidth; reducing S bytes costs S × gamma. Ring 2(n − 1) steps and 2(n − 1)/n × S bytes; recursive doubling ⌈log2 n⌉ steps of S bytes; Rabenseifner 2⌈log2 n⌉ steps and 2(n − 1)/n × S bytes; binomial tree reduce plus broadcast, 2⌈log2 n⌉ steps of S bytes. From Thakur, Rabenseifner and Gropp (2005).
- **Fit:** a straight line through (size, time), each point weighted by 1/time² unless `--plain`. The intercept divided by the algorithm's steps is alpha; its byte factor divided by the slope is the bandwidth. `--algo raw` treats the line as one message.
- **Hierarchy:** A is one ring through all GPUs over one NIC per node; B is one ring per NIC, each carrying 1/g of the data; C is reduce-scatter inside, all-reduce of S/g across nodes, all-gather inside. With `--sharp`, C's middle step costs 2 × alpha + S/g ÷ bandwidth.
- **All-to-all:** pairwise exchange, n − 1 rounds of S/n; half of all data crosses any cut through the middle, n/2 × S/2 bytes each way.
- **Not modeled:** congestion, contention between rings, pipelining inside a step, and NCCL's protocols (module 7).
