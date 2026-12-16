# Lab 11A: Find and drain a gray link

*Course 1 calls this Lab 11A. In this repo it's the folder `labs/09-gray-link`.*

**Time:** about 60 minutes. **Starts from:** the finished fabric (`make up`).
**Course 1, module 11.**

## What

A gray failure is a part that is broken but still looks up: a link that loses
a few packets in a hundred, a port with a dirty optic. Nothing goes down, so
nothing alarms, and BGP keeps sending traffic across it. In this lab a link in
the fabric starts losing packets without telling you which one. You measure
the damage to a collective, show that the usual checks pass, find the link
from three directions (end to end, hop by hop, and in the counters), drain it
so traffic avoids it, and check the job is healthy again.

## Why

At AI-cluster scale, gray failures cost more than clean ones. A dead link is
routed around in seconds. A link losing 1% of packets slows every collective
that crosses it, and a collective runs at the speed of its slowest hop, so one
bad optic among thousands slows a whole job, every step, for days. Operators
of the largest clusters report that finding these is a large part of the job.
The skill is the method: measure from the edge, narrow down by path, confirm
on the box, drain, then repair.

## How

### Part 1: A healthy baseline

<!-- on: codespace shell -->
```
make links SPEED=200M
make allreduce SIZE=200M
```

Write down the total time and `RETRANS`. On a healthy fabric `RETRANS` is
low: tens, sometimes a hundred or two, on this small lab machine. Those come
from the hosts' own timing, not the network, and the switch `DROPS` counters
stay at 0. A lossy link pushes `RETRANS` into the thousands.

### Part 2: Something breaks

<!-- on: codespace shell -->
```
make break TICKET=3
```

Read the ticket. It is all a user would tell you.

### Part 3: Measure from the edge

<!-- on: codespace shell -->
```
make allreduce SIZE=200M
make check
make pingmesh
```

1. How much slower is the all-reduce, and what happened to `RETRANS`? What do
   `make check` and the 3-ping pingmesh say?

`make check` passes, and the 3-ping pingmesh is all `ok` or shows one pair at
`2/3`, which looks like noise. Three pings can't see a link that loses 3
packets in 100. Send more, faster:

<!-- on: codespace shell -->
```
make pingmesh COUNT=300
```

Now some pairs lose a few percent and others lose none. Each pair of hosts
hashes onto one path, so the pairs that lose packets share a link and the
clean pairs don't use it.

### Part 4: Narrow it down by path

For a pair that lost packets, ask which way it goes. On a pair that lost, run
traceroute from the codespace (replace the address with your lossy pair's
destination):

<!-- on: codespace shell -->
```
docker exec clab-fabric-gpu1 traceroute -n -q 1 10.10.3.11
docker exec clab-fabric-gpu1 traceroute -n -q 1 10.10.4.11
docker exec clab-fabric-gpu3 traceroute -n -q 1 10.10.1.11
```

The second hop is the spine the pair crosses: `10.0.1.x` is spine1,
`10.0.2.x` is spine2. Trace each lossy pair from both ends, as the last line
does for gpu3 back to gpu1. Each direction hashes on its own, and a ping is
lost if either the request or the reply crosses the bad link. Do the same for
a clean pair.

2. Which spine do all the lossy pairs cross? Which leaf do they leave from, or
   arrive at? That leaves one or two candidate links.

### Part 5: Confirm on the box

<!-- on: codespace shell -->
```
make counters
```

3. Which port shows `DROPS`? Does it sit on the link you narrowed down to?

On a real switch the same loss shows as receive errors (FCS or CRC) at the far
end of the link, and as rising error counts in the optic's diagnostics. The
counters confirm the path analysis; neither alone is proof.

### Part 6: Drain it

Draining takes traffic off the link without waiting for the repair. Do it
the way operators do: shut the BGP session first, so both ends withdraw
their routes at once, then shut the port so nothing uses it by accident.

Shutting only the port isn't enough here. The spine's end of the link stays
up, so the spine keeps its session until its hold timer runs out (3 minutes
by default) and goes on sending traffic into a dead link. That's why
production fabrics add BFD (Lab 7B) or drain through BGP first.

Large fabrics go one step gentler still: while the session is up, they make
the path less preferred (BGP graceful shutdown, RFC 8326, or SONiC's `TSA`
for a whole switch), let traffic move off, then shut it. In this two-path
lab the session shutdown is enough.

Open a shell on the leaf at your end of the link (for example
`docker exec -it clab-fabric-leaf2 bash`). The neighbor to shut is the spine's
address on that link:

| Leaf | Port | Faces | Leaf AS | Neighbor |
| --- | --- | --- | --- | --- |
| leaf1 | Ethernet0 | spine1 | 65101 | 10.0.1.0 |
| leaf1 | Ethernet4 | spine2 | 65101 | 10.0.2.0 |
| leaf2 | Ethernet0 | spine1 | 65102 | 10.0.1.2 |
| leaf2 | Ethernet4 | spine2 | 65102 | 10.0.2.2 |

For leaf2 toward spine1 that is:

```
vtysh -c "configure terminal" -c "router bgp 65102" -c "neighbor 10.0.1.2 shutdown"
config interface shutdown Ethernet0
show ip route 10.10.1.0/24
```

The route to the other rack now has one next hop instead of two.

Then measure again:

<!-- on: codespace shell -->
```
make allreduce SIZE=200M
```

4. Is the all-reduce back to its baseline time, with `RETRANS` back near your baseline? What
   did you give up to get there?

The answer to the second part: half of that leaf's uplink bandwidth. With
the default ring, only one flow leaves each leaf at a time, so this job
doesn't notice. A job that fills both uplinks would.

### Part 7: Repair and return to service

The optic is replaced: clear the link's loss (use the link you found), bring
the port back, and check before you call it done.

```
make links LOSS=0 LINK=spine1-leaf2
```

Then on the leaf, bring the port up and the session back (for leaf2 toward
spine1):

```
config interface startup Ethernet0
vtysh -c "configure terminal" -c "router bgp 65102" -c "no neighbor 10.0.1.2 shutdown"
```

Give BGP a few seconds, then from the codespace:

```
make pingmesh COUNT=300
make grade
```

Return to service only when the loss test is clean. A link that comes back
still lossy is worse than a link that stays drained.

## Check yourself

- Why did `make check` pass with a lossy link?
- You have 2,000 leaves. How would you find a gray link without running
  traceroute by hand? (Course 1, module 11, section 4.)
- Why drain before you repair, instead of repairing straight away?
