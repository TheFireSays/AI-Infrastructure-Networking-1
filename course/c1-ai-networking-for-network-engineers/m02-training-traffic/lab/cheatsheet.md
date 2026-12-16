# Cheat sheet: Lab 2: Training traffic on the wire

Every command this lab uses, in the order you meet them. Run them in the codespace terminal, from the labs repository's top folder. The lab guide has what each result means.

## Part 1: One step in numbers

```text
An 8B model trains in bf16 on 256 H100s at 40% MFU with 400G NICs and 4 million tokens per step. How long is the compute per step and the backward pass, how many bytes does each GPU send in the ring all-reduce, how long does it take, and how much is exposed?
```

## Part 2: Data parallel as a ring

```bash
make up
make check
make links SPEED=200M
make counters-clear
make traffic PATTERN=ring SIZE=50M
make counters
```

The flow log is saved as `results/flows-ring.csv`.

## Part 3: Pipeline and all-to-all

```bash
make counters-clear
make traffic PATTERN=pipeline SIZE=50M
make traffic PATTERN=alltoall SIZE=60M
make counters
```

## Part 4: Placement

```text
Two servers of 8 GPUs with 400G NICs. An 8B model with 8-way tensor parallel and 2-way data parallel, tensor parallel innermost. What crosses between the servers, how many GB per GPU per step, and how long does it take?
```

## Rules of thumb

- Ring all-reduce: each GPU sends about 2 × the gradient bytes.
- bf16 gradients: 2 bytes × parameters.
- Compute per step: 6 × parameters × tokens ÷ (GPUs × peak × MFU). Backward is about 2/3.
- Tensor and expert parallel go innermost; data and pipeline can cross the fabric.
