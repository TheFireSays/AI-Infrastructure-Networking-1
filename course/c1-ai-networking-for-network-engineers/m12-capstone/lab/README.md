# Capstone workbook

Course 1, module 12. About 5 to 6 hours, in as many sittings as you like. **Needs:** your AI calculator kit or the [manual worksheet](../../m00-start-here/lab/manual-worksheet.md) for part 1, and your lab codespace for parts 2 to 4.

Read lecture 12.1, The brief, first. Do part 1 before you open the [sample answer](sample-answer.md) or watch 12.2, and score it with the [rubric](rubric.md).

Parts 2 to 4 wrap [Lab 12A, Capstone](../../../../labs/10-capstone/README.md) from the fabric.

## What

Two halves. On paper: take a training job and write what its fabric must do. On the fabric: build it from blank switches, sign it off, and keep it running through five tickets.

## Why

This is the job. Someone hands you a workload and asks what network it needs, then expects it to keep working when things fail.

## How

### Part 1: The requirements (about 2 hours)

**Step 1: Sizes, by hand.** Use the manual worksheet (or the kit) and write down, showing your steps:

1. The total training state at 16 bytes per parameter (worksheet 2). The job: a mixture-of-experts model with 46.7B parameters in all, 12.9B active per token (8 experts per layer, top 2), trained on 64 GPUs (8 servers of 8, 989 TFLOP/s bf16, 80 GB each, 400G NIC per GPU) with 2,097,152 tokens per step. Does it fit on one GPU? On one server?
2. The compute per step at 40% utilization, and how long the backward pass is (worksheet 12).
3. The expert gradient bytes per GPU in bf16, if the 8 experts of each layer are split over the 8 GPUs of a server (the expert weights are 45.1B of the 46.7B).
4. Which traffic runs every layer, and which once per step (module 2, worksheet 3). Which can overlap with compute, and how much of it would still show at the end of backward (worksheet 12)?

**Step 2: The team's placement table.** The ML team ran five placements through their planning tool and sent you this. "State" is the training state per GPU; "busiest NIC" and "busiest NVLink" are the seconds of traffic on the busiest link per step, before any overlap; "on rail" is the share of bytes leaving a server that go GPU i to GPU i of another server.

| | Placement | State per GPU | Busiest NIC | Busiest NVLink | On rail | Bytes across servers per step |
| --- | --- | --- | --- | --- | --- | --- |
| A | dp 64, ep 8, FSDP | 11.7 GB | 0.78 s | 0.15 s | 96% | gradients only, about 2 TB |
| B | dp 64, ep 8, no FSDP | 115.8 GB | 0.52 s | 0.15 s | 96% | gradients only |
| C | pp 2, dp 32, ep 8, FSDP | 11.7 GB | 0.36 s | 0.14 s | 96% | gradients, plus pipeline activations |
| D | tp 2, dp 32, ep 4, FSDP | 11.7 GB | 0.68 s | 0.28 s | 96% | gradients; adds 4.4 TB of tensor-parallel traffic on NVLink |
| E | tp 2, dp 32, ep 8, FSDP | 11.7 GB | 1.03 s | 0.22 s | 44% | gradients, plus 2.2 TB of expert all-to-all every layer |

Compute is 6.40 s per step for all five. For each placement, answer: does it fit in 80 GB? What crosses the servers, every layer or once a step? Can it hide behind the backward pass (about two thirds of compute)?

**Step 3: Choose, and stress it.** Pick one placement and reject at least two, each with the number that ruled it out. Then, with the worksheet (or the kit), test your choice:

- One expert gets twice the tokens of each of the others. Does the extra traffic land on NVLink or the fabric?
- The NICs are 200G instead of 400G. Does your busiest NIC time still hide?
- Faster GPUs (55% MFU instead of 40%). How long is backward now? Does it still hide?

**Step 4: The server-to-server picture.** For your placement, sketch the traffic between the eight servers. With A, each server sends its gradient ring share to the next: about 246 GB per step each, or 38.5 GB/s averaged over the 6.4 s step. Name the pattern (ring, all-to-all, other) and the busiest pair.

**Step 5: The requirements note.** One page, for someone who will build the network and never saw your workbook:

- **Ports and speeds:** how many, how fast, one per GPU or shared.
- **Topology:** rail-optimized or not, and why, from your on-rail share (module 5).
- **Oversubscription:** how much is acceptable at each tier, from your busiest NIC time and the average load.
- **The biggest risk:** what change would break your design, and what you'd ask the team.

### Part 2: Build and sign off (about 1.5 hours)

Do Lab 12A parts 1 and 2. Write down your baseline all-reduce time and busbw from `make allreduce`. This is the application number you'll hand back after every repair.

### Part 3: Run it (about 1.5 hours)

Do Lab 12A part 3: all five tickets, then one at random. For each, write three lines: the cause, the evidence that proved it, and a `make allreduce` after the fix compared with your baseline. A ticket is closed when the job is back near its baseline, not only when the switch looks clean. Runs in a codespace differ by tens of percent, and a run whose two ring hops share one uplink is slower, so if one run is far above baseline, run it again before you decide the fix isn't finished.

### Part 4: The design note (about 30 minutes)

Do Lab 12A part 4. Then add one paragraph that links it to your part 1 note: what would change to build your 64-GPU fabric from this two-leaf one?

## What to hand in to yourself

- Part 1: the four sizes, your placement choice with two rejections, the stress tests, the server sketch, the requirements note, and your rubric score.
- Parts 2 and 3: the baseline, `make grade STRICT=1` passing, and three lines per ticket, ending with the all-reduce time after the fix.
- Part 4: the design note, including the handoff state.

## Answer key for parts 2 to 4

Ticket causes, to check yourself after you've worked them:

1. leaf2's neighbor statement for spine1 has the wrong remote AS (65199). Fix the AS; the session comes up.
2. One fabric port's MTU is below 9,000. Small pings pass, 9,000-byte DF pings fail on the pairs that cross it. Raise it to 9,100.
3. A link loses 3% (module 11's lab). Find it from pingmesh, path and counters; drain, then clear the loss and return it to service.
4. A leaf is back on the L3 hash (policy 0). Set policy 1; `make grade STRICT=1` passes again.
5. A spine port is shut. Bring it up; check the route has two next hops again.
