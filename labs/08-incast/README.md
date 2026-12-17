# Lab 10A: Incast and buffers

*Course 1 calls this Lab 10A. In this repo it's the folder `labs/08-incast`.*

**Time:** about 45 minutes. **Starts from:** the finished fabric (`make up`).
**Course 1, module 10.**

## What

Incast is many senders, one receiver, all at once. Three hosts each send
their share to gpu3, and the three streams meet at one port: leaf2's
`Ethernet8`, the port down to gpu3. That port can send at its line rate and no
faster, so the rest waits in the port's buffer. When the buffer fills, the
switch drops packets. In this lab you build an incast, find the port where it
happens in the counters, shrink the queue until it overflows, and watch the
drops and the retransmissions they cause.

## Why

Collectives create incast by design: the all-to-all in a mixture-of-experts
layer, the last step of a reduce, a parameter server, many readers hitting one
storage node. A deep buffer hides it at the cost of delay. A shallow buffer,
which is what a fast switch chip has per port, drops. TCP usually recovers
from a drop within a round trip, or after 200 ms if it has to wait for a
timeout. RoCE, the transport most GPU back-end fabrics run, does
far worse: it was built for a network that doesn't drop, which is why those
fabrics run PFC and ECN (Course 2). Here you see the drop happen, and learn to
find it from the counters.

## How

### Part 1: Build the incast

<!-- on: codespace shell -->
```
make links SPEED=200M
make counters-clear
make traffic PATTERN=incast SIZE=50M
make counters
```

Predict before you read the result:

1. Three senders, 50 MB each, all to gpu3, whose link runs at 200 Mbit/s.
   How long must the whole incast take, at best? (150 MB is 1,200 Mbit.)

Read the flow log: each flow got about a third of the port, and the pattern
took about 6 seconds, as the arithmetic says. In the counter table, find
`leaf2 Ethernet8 gpu3`: it sent the most packets of any port. The `DROPS`
column is 0 everywhere and `RETRANS` in the flow log is about 0.

That port has a queue of 10,000 packets, about 90 MB at 9,000 bytes each. That
is far more than a real switch gives one port. The queue soaked
up the burst, so nothing dropped, and every packet waited in line instead.

### Part 2: A small queue

Shrink that one port's queue to 100 packets, about 900 KB. That's small enough
to overflow in this incast. It stands in for the share of a switch's buffer
one port can get under load, but it isn't a model of any real switch's buffer:

<!-- on: codespace shell -->
```
make links QUEUE=100 LINK=leaf2-gpu3
make counters-clear
make traffic PATTERN=incast SIZE=50M
make counters
```

2. Which port shows drops now? Which column of the flow log moved?

The drops are at `leaf2 Ethernet8`, the incast port, and nowhere else. Each
drop shows up again at a sender as `RETRANS`: TCP noticed the missing packet
and sent it again. The pattern still took about 6 seconds, because TCP
recovers quickly and the port never went idle.

3. A RoCE flow that loses one packet goes back and resends everything after
   it (go-back-N). Using your answer to question 2, would you expect this
   incast to finish in about 6 seconds over RoCE? Why not?

### Part 3: How much buffer would it take?

Ask your calculator kit: *Three senders each burst 2 MB into one 200 Mbit/s
port at the same moment, and each sender's own link is also 200 Mbit/s. How
much must the port buffer to drop nothing, and how long does the last byte
wait?*

4. Compare the kit's answer with the 900 KB you just gave the port. Now do the
   same for 63 senders into one 400 Gbit/s port, each bursting 1 MB.

That second number is why no switch buffers its way out of a large incast,
and why the fixes are elsewhere: tell senders to slow down before the buffer
fills (ECN and DCQCN), pause the sender (PFC), or spread the senders' timing
and the receivers (the collective's algorithm and the job's placement).

### Part 4: Put it back

<!-- on: codespace shell -->
```
make links QUEUE=10000 LINK=leaf2-gpu3
make links SPEED=200M
make check
```

## Check yourself

- Why did the drops appear on the leaf's port to gpu3 and not on the spines?
- What does a deep buffer cost an incast, if it doesn't drop?
- Name the two Course 2 mechanisms that keep a RoCE fabric from dropping on
  incast, and what each one does to the sender.
