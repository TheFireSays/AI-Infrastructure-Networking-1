# Lab 7B: Fast failure detection with BFD

*Course 1 calls this Lab 7B. In this repo it's the folder `labs/03-bfd`.*

**Time:** about 45 minutes. **Starts from:** the finished fabric (`make up`, or
your own from Lab 6A if `make check` passes).

## What

BFD (Bidirectional Forwarding Detection) is a tiny hello protocol that runs
between two routers on a link, many times a second. If a few hellos in a row go
missing, BFD declares the path down and tells BGP, which pulls the routes
through that neighbor straight away. In this lab you break one fabric link in a
way BGP can't see quickly, measure how long BGP would take to notice, then turn
on BFD and watch the fabric route around the failure in about two seconds.

## Why

A link that goes fully dark is the easy case: the port goes down, and BGP drops
the session at once. The hard case is a link that stays up but stops carrying
traffic, or carries only some of it. Optics going bad, a buggy line card, or a
congested CPU can all do this. Operators call it a gray failure.

BGP only notices a gray failure when its own keepalives stop arriving. With the
usual timers that's the hold time, 180 seconds here. For those three minutes,
every flow hashed onto the broken path is lost. A training job runs collectives
across every GPU, so one stuck flow stalls all of them: three minutes of a
thousand-GPU job waiting on one link. BFD cuts that wait to under a second, and
on real switches it often runs in the ASIC, so it can be that fast on every
link at once.

## How

All commands run from the codespace terminal, or from a shell on the node the
block names (`docker exec -it clab-fabric-leaf1 bash`). Blocks marked
**codespace** run in the codespace terminal itself.

### Part 1: Break a link the quiet way

Start with a healthy fabric. `make pingmesh` pings every GPU host from every
other one and prints a table:

<!-- on: codespace shell -->
```
make pingmesh
```

Every cell should say `ok`.

Now break the link between leaf1 and spine2 so it drops every packet in both
directions, while both ports stay up. containerlab has a network emulator for
this: it adds loss, delay or jitter to one interface of one node.

<!-- on: codespace shell -->
```
sudo containerlab tools netem set -n clab-fabric-leaf1 -i eth2 --loss 100
sudo containerlab tools netem set -n clab-fabric-spine2 -i eth1 --loss 100
make pingmesh
```

`eth2` on leaf1 is its port to spine2 (`Ethernet4` in SONiC), and `eth1` on
spine2 is its port to leaf1. netem works on the packets a port sends, so it
takes one command for each direction.

1. Some host pairs are lost and others are fine. Why aren't they all lost, and
   why are gpu1 and gpu2 always fine with each other?

Now look at what the routers think:

<!-- on: leaf1 shell -->
```
show interfaces status Ethernet4
vtysh -c 'show bgp summary'
vtysh -c 'show ip route 10.10.3.0/24'
vtysh -c 'show bgp neighbors 10.0.2.0' | grep -i 'hold time'
```

The port to spine2 is up, the BGP session to spine2 is still established, and
the route to gpu3's subnet still has two next hops, one through each spine.
Before you read on, predict:

2. How long will leaf1 keep sending traffic toward spine2 before BGP gives up
   on it?

The hold time is 180 seconds. BGP sends a keepalive every 60 seconds and
declares the neighbor dead after 180 seconds with none. If you wait three
minutes and look again, the session drops and the pings recover. Nobody waits
three minutes on a production fabric.

Repair the link before going on:

<!-- on: codespace shell -->
```
sudo containerlab tools netem set -n clab-fabric-leaf1 -i eth2 --loss 0
sudo containerlab tools netem set -n clab-fabric-spine2 -i eth1 --loss 0
```

### Part 2: Turn on BFD

In SONiC, routing runs in FRR, a set of daemons: `bgpd` for BGP, `zebra` to
program routes, and `bfdd` for BFD. This SONiC image doesn't start `bfdd` by
default. Check, then start it on every switch:

<!-- on: leaf1 shell -->
```
ps -eo args | grep -E 'frr/(bgpd|bfdd)' | grep -v grep
/usr/lib/frr/bfdd -A 127.0.0.1 -d
```

<!-- on: leaf2 shell -->
```
/usr/lib/frr/bfdd -A 127.0.0.1 -d
```

<!-- on: spine1 shell -->
```
/usr/lib/frr/bfdd -A 127.0.0.1 -d
```

<!-- on: spine2 shell -->
```
/usr/lib/frr/bfdd -A 127.0.0.1 -d
```

`-A 127.0.0.1` is the address its management interface listens on, and `-d`
runs it in the background. Started this way, `bfdd` doesn't survive a restart
of the switch; `make reset` brings the fabric back without it.

Now configure BFD for the BGP neighbors. A BFD profile holds the timers: send
a hello every 300 ms, expect one every 300 ms, and declare the path down after
3 missed. Then each BGP neighbor uses the profile. On leaf1, start `vtysh` and
type:

<!-- on: leaf1 vtysh -->
```
configure terminal
bfd
 profile fast
  transmit-interval 300
  receive-interval 300
  detect-multiplier 3
 exit
exit
router bgp 65101
 neighbor 10.0.1.0 bfd profile fast
 neighbor 10.0.2.0 bfd profile fast
 neighbor 10.0.1.0 bfd strict hold-time 1
 neighbor 10.0.2.0 bfd strict hold-time 1
end
```

`bfd strict` tells BGP to trust BFD: drop the session when BFD goes down, and
don't bring it back until BFD is up again. `hold-time 1` sets how long BGP
waits after BFD goes down. Without it, the FRR version in this SONiC image
waits 30 seconds, which is far better than 180 but still forever for a
training job.

BFD needs both ends, so do the same on the other three switches with their own
neighbors:

<!-- on: leaf2 vtysh -->
```
configure terminal
bfd
 profile fast
  transmit-interval 300
  receive-interval 300
  detect-multiplier 3
 exit
exit
router bgp 65102
 neighbor 10.0.1.2 bfd profile fast
 neighbor 10.0.2.2 bfd profile fast
 neighbor 10.0.1.2 bfd strict hold-time 1
 neighbor 10.0.2.2 bfd strict hold-time 1
end
```

<!-- on: spine1 vtysh -->
```
configure terminal
bfd
 profile fast
  transmit-interval 300
  receive-interval 300
  detect-multiplier 3
 exit
exit
router bgp 65100
 neighbor 10.0.1.1 bfd profile fast
 neighbor 10.0.1.3 bfd profile fast
 neighbor 10.0.1.1 bfd strict hold-time 1
 neighbor 10.0.1.3 bfd strict hold-time 1
end
```

<!-- on: spine2 vtysh -->
```
configure terminal
bfd
 profile fast
  transmit-interval 300
  receive-interval 300
  detect-multiplier 3
 exit
exit
router bgp 65100
 neighbor 10.0.2.1 bfd profile fast
 neighbor 10.0.2.3 bfd profile fast
 neighbor 10.0.2.1 bfd strict hold-time 1
 neighbor 10.0.2.3 bfd strict hold-time 1
end
```

Check that the BFD sessions came up and that BGP knows about them:

<!-- on: leaf1 shell -->
```
vtysh -c 'show bfd peers brief'
vtysh -c 'show bgp neighbors 10.0.2.0' | grep -A3 'BFD:'
```

`show bfd peers brief` lists one session per spine, both `up`. The BGP
neighbor shows the BFD timers it's using.

### Part 3: Break it again

Predict first:

3. With hellos every 300 ms and a multiplier of 3, about how long after the
   link breaks should BFD declare it down? And what should happen to the route
   to gpu3's subnet?

Break the same link, then look straight away:

<!-- on: codespace shell -->
```
sudo containerlab tools netem set -n clab-fabric-leaf1 -i eth2 --loss 100
sudo containerlab tools netem set -n clab-fabric-spine2 -i eth1 --loss 100
```

<!-- on: leaf1 shell -->
```
vtysh -c 'show bfd peers brief'
vtysh -c 'show bgp summary'
vtysh -c 'show ip route 10.10.3.0/24'
```

The BFD session to spine2 (`10.0.2.0`) is `down`, the BGP session to spine2
has left Established, and the route to gpu3's subnet has one next hop, through
spine1. Now the hosts:

<!-- on: codespace shell -->
```
make pingmesh
```

Every pair is `ok` again, with the link still broken. spine2 did the same on
its side, so leaf2 stopped sending leaf1's traffic through spine2 too.

4. The fabric has half its bandwidth between leaf1 and the spines now. Why is
   that still better than having both paths in the route?

### Part 4: Repair, and watch it come back

<!-- on: codespace shell -->
```
sudo containerlab tools netem set -n clab-fabric-leaf1 -i eth2 --loss 0
sudo containerlab tools netem set -n clab-fabric-spine2 -i eth1 --loss 0
```

Give it ten seconds, then:

<!-- on: leaf1 shell -->
```
vtysh -c 'show bfd peers brief'
vtysh -c 'show bgp summary'
vtysh -c 'show ip route 10.10.3.0/24'
```

BFD comes up first. Strict mode makes BGP wait for it, then the session
reconnects and the route has two next hops again.

### Start over

`make reset` rebuilds the finished fabric without BFD and with `bfdd` stopped.

## Check yourself

1. What's the difference between a link failure and a gray failure, and which
   one does BGP catch quickly on its own?
2. Why not just set BGP's timers very low, say a 1-second keepalive and a
   3-second hold time, instead of adding BFD?
3. BFD with a 300 ms interval and a multiplier of 3 runs on 64 uplinks of a
   leaf. How many BFD packets a second does that leaf send?
4. What does `bfd strict` add on top of plain `bfd`?

Answers:

1. A link failure takes the port down, so BGP drops the session at once. A
   gray failure leaves the port up while traffic is lost. BGP only notices
   when its keepalives stop arriving for the whole hold time.
2. BGP keepalives run in the switch CPU over TCP, so very short timers on
   hundreds of sessions risk false drops whenever the CPU is busy. BFD is
   built to be light, runs over UDP, and on hardware switches runs in the ASIC
   or a dedicated processor, independent of the control plane.
3. 64 × (1,000 ms ÷ 300 ms) ≈ 213 packets a second, tiny for a switch.
4. Plain `bfd` lets BGP bring a session up without BFD. Strict mode keeps BGP
   down until BFD is up, so a link that's still dropping traffic can't come
   back into the route, and here also lets us set how long BGP waits after BFD
   goes down.

Answers to the questions in the parts:

1. Part 1: each host pair's traffic is hashed onto one path, and the reply
   onto one path back. A pair is lost if either direction goes through
   leaf1 and spine2. gpu1 and gpu2 are both on leaf1, so their traffic never
   leaves the leaf.
2. Part 1: up to 180 seconds, the BGP hold time.
3. Part 3: about 0.9 seconds (3 × 300 ms). With the one-second hold time,
   BGP closes the session about a second after that, and leaf1 drops the
   route through spine2, leaving one next hop through spine1.
4. Part 3: half the bandwidth slows a job down, but a path that loses packets
   stalls it. An RDMA flow that loses packets retransmits and times out, and a
   collective waits for its slowest flow, so one lossy path holds up every GPU.
