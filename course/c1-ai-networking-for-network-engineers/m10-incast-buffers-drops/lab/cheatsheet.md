# Cheat sheet: Lab 10: Incast, buffers and drops

Every command and kit prompt this lab uses, in the order you meet them. Run the commands in the codespace terminal, from the labs repository's top folder, unless a block shows a switch prompt. The lab guide has what each result means, and the [SONiC cheat sheet](../../../../docs/SONIC-CHEATSHEET.md) has the everyday switch commands.

# From Lab 10A: Incast and buffers

The commands in [Lab 10A: Incast and buffers](../../../../labs/08-incast/README.md), by its own parts.

## Lab 10A, Part 1: Build the incast
On codespace shell:

```bash
make links SPEED=200M
make counters-clear
make traffic PATTERN=incast SIZE=50M
make counters
```

## Lab 10A, Part 2: A switch-sized buffer
On codespace shell:

```bash
make links QUEUE=100 LINK=leaf2-gpu3
make counters-clear
make traffic PATTERN=incast SIZE=50M
make counters
```

## Lab 10A, Part 4: Put it back
On codespace shell:

```bash
make links QUEUE=10000 LINK=leaf2-gpu3
make links SPEED=200M
make check
```

