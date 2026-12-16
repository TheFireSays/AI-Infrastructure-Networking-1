# Lab build guide

How this lab repo is put together, and how to add a lab without creating
setup problems for students. Written for the course author.

## Goals

1. Setup is the easy part. A student selects one button and types `make up`.
2. The labs are about networking. Students type switch commands and read
   switch output. No lab asks them to write code.
3. Nothing depends on the student's computer. Everything runs in GitHub
   Codespaces, so every student has the same machine.
4. Every lab is tested on a GitHub runner before a student sees it.

## How it fits together

| Piece | File | What it does |
| --- | --- | --- |
| Machine | `.devcontainer/devcontainer.json` | Codespaces machine: containerlab's own image, 2 cores, 8 GB |
| Switch image | `scripts/get-sonic.sh` | Loads SONiC, from the course mirror if it exists, else from the SONiC build server |
| Fabric | `fabric/fabric.clab.yml` | The nodes and the links between them |
| Switch configs | `fabric/configs/*.sh` | The commands each switch runs at deploy, one file per switch |
| Shortcuts | `Makefile` | `make up`, `make blank`, `make check`, `make down`, `make reset`, `make reset-blank` |
| Command reference | `docs/SONIC-CHEATSHEET.md` | Tested SONiC commands, with sample output |
| Fabric test | `scripts/fabric-check.sh` | BGP, pings and ECMP checks, printed as PASS or FAIL |
| CI | `.github/workflows/lab-check.yml` | Builds the fabric on a GitHub runner and saves results to the `ci-results` branch |
| Image mirror | `.github/workflows/mirror-sonic.yml` | Copies one SONiC build into your GitHub packages |

### Lab helpers on the switch

The SONiC CLI expects every service in its own container and reaches them
with `sudo docker exec`. The lab switch is one container with neither `sudo`
nor `docker`, so `show ip bgp summary`, `show ip route`, `sonic-clear
counters` and others fail out of the box. Each switch file runs
`fabric/configs/lab-shims.sh` first, which adds two small stand-ins and fills
in two fields `show version` needs. They change no forwarding behavior. Each
switch file also turns on counter collection (`counterpoll`), which is off by
default on the virtual switch.

### Why config files are shell scripts

The SONiC container image doesn't read a startup config, and a restarted
SONiC container loses its links. So each switch runs its own file at deploy
(containerlab's `exec`). The files hold the same `config` and `vtysh` commands
a student types, so they double as an answer key. `make reset` rebuilds the
fabric from these files, which is the one fix for almost any broken lab.

## Size limits

Free GitHub accounts get 120 core hours and 15 GB of storage a month.

| Machine | Memory | Free hours a month |
| --- | --- | --- |
| 2-core (the default here) | 8 GB | 60 |
| 4-core | 16 GB | 30 |
| 8-core | 32 GB | 15 |

A SONiC switch uses about 150 MB of memory at rest and needs about 30 seconds
to create its ports. A GPU host (a small Linux container) uses a few MB.

- Keep a lab to 12 switches or fewer on the 2-core machine. Measure before
  going higher: CPU, not memory, runs out first.
- If a lab needs the 4-core machine, say so at the top of the lab, because it
  halves the student's free hours.
- Show full-scale designs (64-port switches, thousands of GPUs, three tiers,
  multiple planes) in the simulators or in diagrams, then build a scaled-down
  copy here, for example 2 to 4 spines and 4 to 8 leaves.

## What the virtual switch can and can't teach

| Works | Doesn't work |
| --- | --- |
| Interfaces, IP addressing | Real line rate, latency or buffer behavior |
| BGP, ECMP, route maps | PFC pauses and ECN marks that react to real congestion |
| Config of QoS, PFC and ECN (the config is checked, the behavior isn't real) | RDMA and NCCL on real GPUs |
| SONiC's databases and services | VM-based images, because Codespaces has no nested virtualization |
| Static SRv6 SIDs on SONiC | SONiC's full SRv6 with IS-IS (needs the SONiC VM image) |
| Counters, with packet counts | LLDP (the daemon isn't in the virtual switch image) |

For congestion behavior, use the course simulators. For segment routing
labs with IS-IS, use FRR containers (`quay.io/frrouting/frr`), which support
SRv6 uSID on the Linux kernel.

## Adding a lab

1. Make a folder `labs/NN-short-name/` with a `README.md` in the course's
   What, Why, How layout.
2. If the lab changes the fabric, change `fabric/fabric.clab.yml` and the
   files in `fabric/configs/`. Keep the starting fabric working: a lab that
   needs a different topology gets its own `.clab.yml` in its folder.
3. Add checks for the lab's end state to `scripts/fabric-check.sh` or a
   check script in the lab folder.
4. Students should configure the switches, not run scripts. Start the lab from
   a state that leaves the lab's own work undone (`make blank` empties every
   switch; a later lab can add its own mode the same way, in the
   `MODE` block at the top of each switch's config file). Mark each command
   block a student types with `<!-- on: NODE shell -->` or
   `<!-- on: NODE vtysh -->` just above it, so a test can run exactly what the
   page says. `tests/run-lab01.sh` shows how.
5. Push to `main`. The `lab-check` workflow builds the fabric on a GitHub
   runner and writes the results to the `ci-results` branch.
6. Read the results, then work through the lab yourself in a codespace.

## Pinning the SONiC image

`get-sonic.sh` downloads the newest build on the SONiC `202511` branch unless
a mirror copy exists. A new build can change command output. To give every
student the same build:

1. In the repo's Actions tab, run **mirror-sonic**.
2. In your GitHub profile, open Packages, then `sonic-vs`, then Package
   settings, and set the visibility to Public. Students can't pull a private package.
3. `get-sonic.sh` then pulls `ghcr.io/thefiresays/sonic-vs:202511` first.

To move to a newer SONiC release, run the mirror with the new branch name,
change `BRANCH` and `MIRROR` in `get-sonic.sh` and the image name in
`fabric/fabric.clab.yml`, then let `lab-check` run.

## Before students see it

- Make the repo public, or a template repo, so students can open it in their
  own codespaces. A codespace on a private repo only works for people you add.
- Make the `sonic-vs` package public.
- Check Udemy's current rules on course material hosted elsewhere before
  linking a public lab repo from a paid course.
- Run through every lab yourself in a fresh codespace.
