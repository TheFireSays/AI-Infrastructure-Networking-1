# Cheat sheet: Capstone workbook

Every command and kit prompt this lab uses, in the order you meet them. Run the commands in the codespace terminal, from the labs repository's top folder, unless a block shows a switch prompt. The lab guide has what each result means, and the [SONiC cheat sheet](../../../../docs/SONIC-CHEATSHEET.md) has the everyday switch commands.

# From Lab 12A: Capstone: build it, sign it off, keep it running

The commands in [Lab 12A: Capstone: build it, sign it off, keep it running](../../../../labs/10-capstone/README.md), by its own parts.

## Lab 12A, Part 1: Build
On codespace shell:

```bash
make blank
```

## Lab 12A, Part 2: Sign it off
On codespace shell:

```bash
make grade STRICT=1
```

On codespace shell:

```bash
make links SPEED=200M
make allreduce SIZE=200M
```

## Lab 12A, Part 3: Run it
```bash
make break TICKET=1
```

