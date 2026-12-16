# Lab 2: Training traffic on the wire

**Time:** about 2 hours. **Needs:** your lab codespace with the fabric up (parts 2 and 3), and your AI calculator kit or the [by-hand worksheet](../../m00-start-here/lab/by-hand-worksheet.md) (parts 1, 3 and 4).

The lab fabric has four hosts and no GPUs, but it can send the traffic a GPU job sends. You'll send a data-parallel ring, a pipeline and an all-to-all, fill in a traffic matrix for each, and read the switch counters to see which ports carried them. The kit does the real-sized arithmetic; you check one number in each part **by hand**. The answer key is at the end.

## What

You'll time one training step with the kit and find when the gradient all-reduce hides, send three parallelism patterns across the fabric and map each one, and place a 16-GPU job on two servers, then break the placement on purpose.

## Why

A traffic matrix, who sends how much to whom, is the input to every fabric design. In a GPU cluster, the job's parallelism and placement decide it. This lab is how you'd read one before anybody asks you to size a fabric for it.

## How

### Part 1: One step in numbers

Ask the kit for each of these, for an 8B model in bf16 on 256 H100s at 40% MFU with 400G NICs. Check the all-reduce time **by hand**.

| | 4 million tokens per step | 1 million tokens per step |
| --- | --- | --- |
| Compute per step | | |
| Backward pass (about 2/3 of it) | | |
| Gradient bytes | | |
| Ring all-reduce bytes per GPU | | |
| All-reduce time | | |
| Exposed time | | |

Answer:

1. At which batch does the all-reduce hide? At the other, what share of the step is spent waiting on the network?
2. Ask the kit for the minimum tokens per GPU below which the all-reduce can't hide. How many tokens per GPU do the two batches give?
3. Swap to 800G NICs. What happens to the threshold, and does the 1-million-token step hide now?

### Part 2: Data parallel as a ring

Start the fabric if it isn't running, give every link the lab speed of 200 Mbit/s so your times are repeatable, clear the counters, send a ring and read the counters:

<!-- on: codespace shell -->
```
make up
make check
make links SPEED=200M
make counters-clear
make traffic PATTERN=ring SIZE=50M
make counters
```

SONiC refreshes its counters every few seconds; if they look empty, wait a moment and run `make counters` again.

Fill in the traffic matrix from the flow log, in MB. Rows send, columns receive.

| | gpu1 | gpu2 | gpu3 | gpu4 |
| --- | --- | --- | --- | --- |
| **gpu1** | - | | | |
| **gpu2** | | - | | |
| **gpu3** | | | - | |
| **gpu4** | | | | - |

Answer:

4. Which two flows cross from one leaf to the other? How can you tell from the matrix, without the counters? (gpu1 and gpu2 are on leaf1, gpu3 and gpu4 on leaf2.)
5. In the counters, which of leaf1's uplinks, Ethernet0 to spine1 or Ethernet4 to spine2, carried the most packets out? Why only one, or both?
6. Did the cross-leaf flows run much slower than the same-leaf ones? Why not?
7. Ask the kit: an 8B model on 4 GPUs with a ring all-reduce. How many GB does each GPU send per step? With FSDP? Check the ring number **by hand**.

### Part 3: Pipeline and all-to-all

Send a pipeline, then an all-to-all:

<!-- on: codespace shell -->
```
make counters-clear
make traffic PATTERN=pipeline SIZE=50M
make traffic PATTERN=alltoall SIZE=60M
make counters
```

Fill in a traffic matrix for each, the same way as part 2.

Answer:

8. How many of the pipeline's flows cross between leaves? How many of the all-to-all's?
9. What share of the all-to-all's bytes crossed between leaves? What happens to that share as a fabric grows to hundreds of hosts split over many leaves?
10. The all-to-all has three times the flows of the ring. Did it take three times as long? Why not?
11. Ask the kit, for a model with hidden size 4,096, 32 layers, one sequence of 4,096 tokens per micro-batch and 8 micro-batches: how many bytes does each GPU send per step for 4-way tensor parallel? For one pipeline hand-off per micro-batch? For expert parallel at top-2 over 8 GPUs? Which belong on scale-up and which can go scale-out?

### Part 4: Placement

Work on paper, with the kit. Two servers of 8 GPUs, joined by 400G NICs. Ranks 0 to 7 are on server 1, 8 to 15 on server 2.

Job A is an 8B model with 8-way tensor parallel × 2-way data parallel.

12. Number the ranks with tensor parallel innermost: ranks 0 to 7 are one tensor-parallel group. What crosses between the servers, how many GB per GPU per step, and how long is it on 400G? Ask the kit, and check the time **by hand**.
13. Now number them the other way round: tensor-parallel groups are {0, 2, 4, ...} and {1, 3, 5, ...}. What crosses between the servers now, and why is that much worse than the byte count alone suggests?

Job B is 4-way tensor × 2-way pipeline × 2-way data parallel, numbered tensor first, then data, then pipeline, as Megatron-LM does.

14. Which ranks hold pipeline stage 1, and which hold stage 2? Which kind of traffic is the only one that leaves each server?
15. Sketch Job B's 16-by-16 traffic matrix: mark the tensor-parallel squares, the data-parallel cells and the pipeline cells. Which are bright, which dim, which faint?
16. Treat each leaf of the lab fabric as one server. Which of the three patterns you sent looks most like a well-placed job?

## Check yourself

- Can you say, for a training job, whether the gradient all-reduce hides, and what would change that?
- Can you fill in a traffic matrix from a flow log, and say which cells cross the fabric?
- Can you say where each parallelism belongs, and why?
- Can you spot a bad placement from the rank numbering alone?

## Answer key

**Part 1.**

| | 4M tokens | 1M tokens |
| --- | --- | --- |
| Compute per step | about 1.9 s | about 0.47 s |
| Backward pass | about 1.26 s | about 0.32 s |
| Gradient bytes | 16 GB | 16 GB |
| Ring all-reduce bytes per GPU | about 32 GB (2 × 255/256 × 16) | about 32 GB |
| All-reduce time | about 0.64 s | about 0.64 s |
| Exposed time | none | about 0.32 s |

1. It hides at 4 million tokens. At 1 million, about 0.32 s of a 0.8 s step is waiting: about 40%.
2. About 7,900 tokens per GPU. 4 million ÷ 256 is about 15,600, above it; 1 million ÷ 256 is about 3,900, below it.
3. It halves, to about 3,950. The all-reduce drops to about 0.32 s, the same as the backward pass: just about hidden, with no room to spare.

**Part 2.** gpu1 to gpu2, gpu2 to gpu3, gpu3 to gpu4 and gpu4 to gpu1 are each 50 MB; every other cell is empty.

4. gpu2 to gpu3 and gpu4 to gpu1: in each, the sender and receiver are on different leaves.
5. Each cross-leaf flow is one TCP flow, so ECMP hashes it onto one spine. gpu2 to gpu3 leaves leaf1 on one uplink; which one depends on the hash. The other uplink may show fewer packets out: those are gpu1's acknowledgements going back to gpu4, which ECMP may hash onto the other spine. Either pattern is right.
6. No, not by much. Each host sends one flow and receives one, and the fabric is 1:1, so no link is shared. Differences of tens of percent are the virtual lab's noise.
7. About 24 GB: 2 × 3/4 × 16 GB. With FSDP, about 1.5 times that, 36 GB.

**Part 3.** Pipeline: gpu1 to gpu2, gpu2 to gpu3, gpu3 to gpu4, 50 MB each. All-to-all: every off-diagonal cell is 20 MB.

8. One of the pipeline's three, gpu2 to gpu3. Eight of the all-to-all's twelve.
9. Two-thirds. With many leaves, almost all of it leaves its own leaf, and about half crosses any cut through the middle of the fabric: that's why an all-to-all uses all of the bisection bandwidth.
10. No, nowhere near: in four test runs the ring took about 3.3 to 3.7 s and the all-to-all about 3.7 to 5 s, 10 to 40% longer. Each host sends about the same total, 60 MB against the ring's 50, through one 200 Mbit/s link, so the limit is each host's own link, not the number of flows. On an oversubscribed fabric, the share that crosses the middle would matter too.
11. Tensor parallel about 51 GB per GPU per step; one pipeline hand-off 4,096 × 4,096 × 2 = about 33.5 MB per micro-batch; expert parallel about 60 GB per GPU per step. Tensor and expert parallel belong on scale-up; pipeline can go scale-out.

**Part 4.**

12. Only the data-parallel gradient all-reduce, between each rank and its twin on the other server: each GPU's gradients are 16 GB ÷ 8 = 2 GB, and a 2-way all-reduce sends 2 × 1/2 × 2 = 2 GB per GPU per step. About 40 ms at 50 GB/s, and it hides behind the backward pass.
13. Every tensor-parallel ring now has members on both servers, so tensor-parallel traffic crosses the NICs: the busiest NIC carries about 60 GB per step, about 1.2 seconds. And it can't hide: it's on the critical path inside every layer, where on NVLink it took a ninth of that.
14. Ranks 0 to 7 hold stage 1 (two tensor-parallel groups, 0 to 3 and 4 to 7, which are data-parallel copies of each other); ranks 8 to 15 hold stage 2. Only the pipeline hand-offs, rank r to rank r + 8, leave each server.
15. Four bright 4-by-4 squares on the diagonal (tensor parallel); dimmer cells joining rank r and r + 4 inside each server (data parallel); faint cells joining rank r and r + 8 between the servers (pipeline).
16. The pipeline: only one hand-off crossed between leaves, the way a well-placed job sends only its lightest traffic across the fabric.
