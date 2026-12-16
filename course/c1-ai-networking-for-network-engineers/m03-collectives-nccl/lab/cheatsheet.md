# Cheat sheet: Lab 3: Collectives on the wire

Every command and kit prompt this lab uses, in the order you meet them. Run the commands in the codespace terminal, from the labs repository's top folder. The lab guide has what each result means.

## Part 1: The ring on paper

```text
Ring all-reduce of 64 MB on 16 GPUs, 400G links, alpha 5 µs. How long, and how much of that is alpha?
```

## Part 2: Run a ring all-reduce

```bash
make up
make check
make links SPEED=200M
make counters-clear
make allreduce SIZE=200M
make counters
```

Each run adds one line to `results/allreduce.csv`: size, ring order, total time and retransmits.

## Part 3: One slow link

```bash
make links SPEED=50M LINK=leaf2-gpu3
make allreduce SIZE=200M
make links SPEED=200M
```

## Part 4: Ring order

```bash
make counters-clear
make allreduce SIZE=200M RING="gpu1 gpu3 gpu2 gpu4"
make counters
```

## Part 5: All-to-all against the bisection

```text
An all-to-all of 64 MB per GPU on 16 GPUs with 400G NICs. How many bytes cross the middle of the fabric each way, and how long does it take at full bisection, at 2:1 and at 4:1 oversubscription? What's the limit set by the GPUs' own NICs?
```

## Part 6: Read an nccl-tests table

Open `data/all_reduce_perf-16.txt` in the browser, then:

```text
These are nccl-tests all_reduce_perf rows for 16 ranks, one GPU and one 400G NIC per server. Recompute algbw and busbw for each from size and time, and say what percentage of a 400G NIC the busbw is.
```

## Part 7: Annotate three NCCL logs

Open each log in the browser and use the find box (Ctrl+F or Cmd+F) for:

| Find | Tells you |
| --- | --- |
| `Using network` | IB means RDMA; Socket means TCP |
| `NET/IB : Using` | The RDMA NICs NCCL found |
| `Channel 00/16` | The ring order for one channel |
| `GDRDMA` | Connections using GPUDirect RDMA |
| `via NET/IB/0` to `via NET/IB/7` | Connections on each NIC |
| `WARN` | Anything NCCL complained about |

## Part 8 (optional): Find alpha and beta

```bash
make allreduce SIZE=200M
make allreduce SIZE=40M
```

```text
A 4-rank ring all-reduce took T1 seconds at 200 MB and T2 seconds at 40 MB. Fit time = 6 × alpha + 1.5 × size ÷ bandwidth and give alpha and the bandwidth in Mbit/s.
```

## Rules of thumb

- Ring all-reduce: each GPU sends **2(N − 1)/N × S**, just under twice the vector, in **2(N − 1)** steps.
- **busbw = algbw × 2(N − 1)/N** for all-reduce; (N − 1)/N for all-gather, reduce-scatter and all-to-all.
- Across servers, compare busbw with **one server's NICs added together**: 50 GB/s for one 400G NIC, 400 GB/s for eight.
- A healthy fabric's peak busbw is **above about 80%** of that.
- **A ring runs at the speed of its slowest hop.** One slow link slows every GPU.
- An all-to-all sends **half its bytes across the middle**: it's the bisection test.
- In an NCCL log: `Using network Socket` is no RDMA; no `GDRDMA` is no GPUDirect; uneven `via NET/IB/N` counts are unused NICs.
- Below **alpha × bandwidth**, a faster link barely helps; only a lower alpha does.
