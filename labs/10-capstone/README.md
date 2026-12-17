# Lab 12A: Capstone: build it, sign it off, keep it running

*Course 1 calls this Lab 12A. In this repo it's the folder `labs/10-capstone`.*

**Time:** 3 to 4 hours, in as many sittings as you like.
**Starts from:** blank switches (`make blank`). **Course 1, module 12.**

## What

You build the whole fabric from blank switches, tune it for a training job,
sign it off with `make grade`, and then run it: five trouble tickets, one at a
time, each a real kind of failure described only by what the users noticed.
For each one you find the cause, fix it on the switches, and close it with
`make grade`. You finish with a short design note for the fabric you built.

## Why

Everything in the course comes together here: the addressing plan and BGP
from module 6, MTU and BFD from module 7, hashing from module 9, the counters
and the method from modules 10 and 11. Building a fabric once teaches the
commands. Running it is the job.

## How

### Part 1: Build

<!-- on: codespace shell -->
```
make blank
```

Build the fabric the way Lab 6A taught you: addresses on every port, BGP on
every switch, `maximum-paths` so both spines are used. Lab 6A has every
command if you need it; try first from your own notes and the design sheet
from module 6.

When `make check` passes, tune it for a training job:

- Jumbo frames end to end. The hosts are at 9,000; check every switch port is
  at least that (Lab 7A).
- Hashing on the full 5-tuple on both leaves (Lab 6B). Note that this setting
  lives in the switch's kernel, not its configuration files. `make save` and
  `make restore` carry it in the lab; on a real switch it must be saved.
- BFD on the BGP sessions, so a dead link is noticed in under a second
  (Lab 7B). Optional: `make grade` doesn't check it, your design note should
  say whether you'd turn it on.

### Part 2: Sign it off

<!-- on: codespace shell -->
```
make grade STRICT=1
```

`STRICT=1` makes the 5-tuple hash a requirement. Fix whatever fails until
every line says PASS. This is your fabric's acceptance test.

Set the links to a real speed and record a baseline you will compare against
all afternoon:

<!-- on: codespace shell -->
```
make links SPEED=200M
make allreduce SIZE=200M
```

### Part 3: Run it

There are five tickets. Take them in any order, one at a time:

```
make break TICKET=1
```

For each one:

1. Read the ticket. Write down what you would check first, and why.
2. Measure: `make allreduce`, `make pingmesh` (and `COUNT=300`),
   `make counters`, `make links`, and the switch commands you know.
3. Find the cause and fix it on the switches, the way you would on a real
   fabric. `make reset` is not a fix.
4. Run `make grade STRICT=1` until it passes, and `make allreduce` to show
   the job is back to its baseline.
5. Write three lines in your notes: the cause, the evidence that proved it,
   and the all-reduce time after the fix next to your baseline. A ticket is
   closed when the job is back near its baseline, not only when the switches
   look clean. Runs here differ by tens of percent, so if one run is far off,
   run it again before you decide.

`make break TICKET=list` lists the tickets by title. Running `make break`
with no ticket number picks one at random, which is the better test once you
have done all five.

Hints, if you're stuck for more than twenty minutes on one:

- Ticket 1: one BGP session isn't up. `show bgp summary`, then
  `show bgp neighbors <address>` on both ends. What does each side think the
  other's AS is?
- Ticket 2: small pings work, so the path exists. Try a 9,000-byte ping with
  DF set between every pair, then compare `show interfaces status` at both
  ends of each link.
- Ticket 3: Lab 11A.
- Ticket 4: Lab 6B, and `sysctl net.ipv4.fib_multipath_hash_policy`.
- Ticket 5: `show interfaces status` on the spines.

### Part 4: The design note

One page, for a colleague who will run this fabric after you:

- The addressing plan and AS numbers, and why you chose them.
- The MTU on every kind of port, and why.
- How the leaves hash, and what that means for a job with few large flows.
- What you would monitor so that tickets 2, 3 and 4 are caught before a user
  notices, and which counter or test catches each one.
- One thing you would change to scale this design to 64 leaves.
- The state you hand over: the last `make grade STRICT=1` result, and your
  baseline and final all-reduce times.

## Check yourself

- Which of the five failures would BFD have caught, and which can't it see?
- Which failures did `make check` miss? What does that tell you about the
  difference between "up" and "healthy"?
