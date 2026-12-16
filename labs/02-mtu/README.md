# Lab 7A: MTU, jumbo frames and path MTU discovery

*Course 1 calls this Lab 7A. In this repo it's the folder `labs/02-mtu`.*

**Time:** about 50 minutes. **Starts from:** the finished fabric (`make up`, or
your own from Lab 6A if `make check` passes).

## What

The MTU (maximum transmission unit) is the largest IP packet a link will
carry. Every port on the path has one, and the smallest on the path wins. In
this lab you measure the fabric's MTU end to end, shrink one port and watch the
GPU host find the new limit by itself (path MTU discovery), then set up the
failure that really hurts: two ends of one link that disagree. You'll see BGP
stay up while big packets vanish, and learn the commands that find it.

## Why

AI training traffic is almost all large transfers. RDMA NICs send them in
frames of a fixed size, set when a connection starts (up to 4,096 bytes of
data plus headers), and they don't fall back to IP fragmentation the way some
TCP traffic can. So every link on every path has to carry the full frame.
Fabrics are built with jumbo MTUs for that reason: 9,000 on the hosts and a
little more on the switches, so the hosts are always the limit.

One link set back to 1,500 by mistake, say after a port is replaced, doesn't
take anything down. Pings with default sizes work and BGP stays up. Only large
packets on paths through that link are lost, which on a training job shows up
as one slow or stuck collective, not as an outage. That's why MTU is one of the
first things to check when "the network looks fine" but jobs are slow.

## How

All commands run from the codespace terminal. `docker exec` runs a command
on one node; `docker exec -it clab-fabric-leaf1 bash` gives you a shell on it
if you'd rather type there.

### Part 1: Measure the fabric

Look at the MTUs along the path from gpu1 to gpu3:

<!-- on: gpu1 shell -->
```
ip link show eth1
```

<!-- on: leaf1 shell -->
```
show interfaces status Ethernet0
show interfaces status Ethernet8
```

gpu1's link says `mtu 9000`. The switch ports say 9100 in the `MTU` column.

Before you run the next command, predict: what's the largest ping payload
that gets from gpu1 to gpu3 without being split up? A ping's payload sits
inside an 8-byte ICMP header and a 20-byte IP header, and the IP packet has to
fit the MTU.

<!-- on: gpu1 shell -->
```
ping -c 2 -M do -s 8972 10.10.3.11
ping -c 2 -M do -s 8973 10.10.3.11
```

`-M do` sets the IP "don't fragment" (DF) bit, so no router may split the
packet. `-s` is the payload size.

1. Which of the two worked, and where did the other one fail?

The answer: 8,972 + 8 + 20 = 9,000 fits gpu1's own MTU and every switch port
after it, so it crosses the fabric. 8,973 never leaves gpu1. Its own kernel
refuses with `message too long, mtu=9000`, because gpu1's port is the smallest
on the path. That's the design: the hosts are the limit, not the switches.

### Part 2: Shrink one port, watch the host find out

Make gpu3's link a plain 1,500-byte Ethernet link, as if gpu3 were a server
someone forgot to set up for jumbo frames. Both ends of the link change: the
switch port and the host.

<!-- on: leaf2 shell -->
```
config interface mtu Ethernet8 1500
show interfaces status Ethernet8
```

<!-- on: gpu3 shell -->
```
ip link set eth1 mtu 1500
```

Predict: gpu1 sends the same 9,000-byte packet with DF set. It leaves gpu1
fine and crosses a spine fine. What happens at leaf2, and what does gpu1 hear?

<!-- on: gpu1 shell -->
```
ping -c 3 -M do -s 8972 10.10.3.11
```

The first reply is `Frag needed and DF set (mtu = 1500)`, sent by leaf2 from
the address of the uplink the packet arrived on (10.0.1.3 or 10.0.2.3,
depending on which spine the hash picked). The next two fail on gpu1 itself:
`message too long, mtu=1500`.

2. Why did the second and third pings fail locally, without being sent?

Ask gpu1 what it now knows about the path:

<!-- on: gpu1 shell -->
```
ip route get 10.10.3.11
tracepath -n 10.10.3.11
```

`ip route get` shows `cache ... mtu 1500`: gpu1 stored the smaller MTU for
this destination for about 10 minutes. `tracepath` walks the path hop by hop
and reports `pmtu 1500`. This is path MTU discovery (RFC 1191): the router
that can't forward a packet with DF set drops it and sends an ICMP
"fragmentation needed" message with its MTU, and the sender remembers it.

3. Path MTU discovery only works if that ICMP message gets back. What would
   gpu1 see if a firewall between leaf2 and gpu1 dropped ICMP?

Now clear gpu1's cache and send the big packet with fragmentation allowed:

<!-- on: gpu1 shell -->
```
ip route flush cache
ping -c 3 -M dont -s 8972 10.10.3.11
```

`-M dont` clears DF, so leaf2 may now split the packet: it sends each one on
to gpu3 as 1,500-byte fragments, gpu3 puts them back together, and the
replies come back.

4. RDMA traffic can't do this. Why is fragmentation a poor fallback for a
   fabric carrying training traffic even where it's allowed?

Put both ends back:

<!-- on: leaf2 shell -->
```
config interface mtu Ethernet8 9100
```

<!-- on: gpu3 shell -->
```
ip link set eth1 mtu 9000
```

Why both ends? Part 3 shows what happens when only one end changes.

### Part 3: Two ends that disagree

This is the failure you'll meet in real fabrics. Set leaf1's uplink to
spine1 to 1,500, and leave spine1's end at 9,100:

<!-- on: leaf1 shell -->
```
config interface mtu Ethernet0 1500
```

Predict before you look: does the BGP session between leaf1 and spine1 stay
up? Do small pings across the link work? Do big ones?

<!-- on: leaf1 shell -->
```
vtysh -c 'show bgp summary'
ping -c 2 -M do -s 1472 10.0.1.0
```

<!-- on: spine1 shell -->
```
ping -c 3 -M do -s 4000 10.0.1.1
```

BGP stays `Established`. The 1,500-byte ping from leaf1 works. spine1's
4,028-byte ping is simply lost: no error, no ICMP message, 100% loss.

5. Why does spine1 get no "fragmentation needed" message back?
6. Why doesn't BGP notice?

The answers: spine1's own port allows 9,100, so spine1 sends the packet. The
packet makes it onto the wire and then leaf1's port refuses to receive a
frame bigger than its own MTU. No router along the way was asked to forward
something too big, so nobody sends an ICMP message: the packet just
disappears. BGP doesn't notice because its keepalives are small, and when TCP
sets up the session each end announces the largest segment it can take (the
MSS, derived from its own MTU). spine1 sends leaf1 segments that fit 1,500.

### Part 4: Find it like an operator

Pretend you don't know what you changed. Jobs between some GPUs are slow, the
fabric "looks fine". The fast check is to compare the two ends of every
link:

<!-- on: leaf1 shell -->
```
show interfaces status Ethernet0
```

<!-- on: spine1 shell -->
```
show interfaces status Ethernet0
```

leaf1 says 1500, spine1 says 9100 on the same cable. A test ping at the full
size, with DF set, between the two ends of each link confirms it, as you did
in Part 3.

7. In a fabric of 2,000 links, how would you check every link without
   logging into both ends of each by hand? (The
   [cheatsheet's database section](../../docs/SONIC-CHEATSHEET.md) shows where
   SONiC keeps its config. Think about what you'd compare.)

Fix it:

<!-- on: leaf1 shell -->
```
config interface mtu Ethernet0 9100
```

Then from the codespace terminal run `make check`. Every line should pass.

If you change an MTU and want it to survive a restart of the switch, run
`config save -y` on it afterwards. This lab doesn't need that.

### Start over

`make reset` rebuilds the finished fabric with every MTU at its default.

## Check yourself

1. A host has MTU 9,000. What's the largest ICMP payload it can send with DF
   set, and the largest TCP payload in one packet?
2. Why are the switch ports set a little higher than the hosts (9,100 against
   9,000)?
3. In Part 2, which device sent the "fragmentation needed" message, and why
   that one?
4. In Part 3, gpu1 sends large packets to gpu3 and some of them take the
   path through spine1. Which direction loses packets, gpu1 to gpu3 or gpu3 to
   gpu1, and does the sender get told?

Answers:

1. 8,972 bytes of ICMP payload (9,000 minus 20 of IP and 8 of ICMP). For TCP,
   8,960 (9,000 minus 20 of IP and 20 of TCP), which is the MSS it announces.
2. So the host is always the smallest MTU on the path. A switch MTU set a
   little higher has room for anything a host can send, and the host's own
   check catches oversize packets before they leave.
3. leaf2, the router whose next link (to gpu3) was too small. It's the only
   device that had to forward a packet bigger than its outgoing MTU.
4. gpu3 to gpu1. Going out, leaf1 is asked to forward a big packet onto its
   1,500 port, so it sends gpu1 a "fragmentation needed" message and gpu1
   adapts. Coming back, spine1 sends the big packet onto a 9,100 port, and
   leaf1's 1,500 port drops it on receipt. gpu3 hears nothing, so it keeps
   sending and keeps losing them.

Answers to the questions in the parts:

1. Part 1: 8,972 worked; 8,973 failed on gpu1 itself.
2. Part 2: gpu1 cached the 1,500 MTU from leaf2's message, so its own kernel
   refused anything bigger with DF set.
3. Part 2: the big pings would just time out with no explanation, and TCP
   connections would hang as soon as they sent a full-size segment. This is
   called a PMTUD black hole.
4. Part 2: one lost fragment loses the whole packet, reassembly costs the
   receiver CPU and memory, and fragments break the ECMP hash (only the first
   fragment carries the UDP ports). RDMA NICs don't fragment at all.
5. Part 3: no router had to forward a packet bigger than its outgoing link.
   The drop happens when leaf1 receives it.
6. Part 3: keepalives are small, and TCP picked segment sizes from each end's
   own MTU.
7. Part 4: pull the MTU of every port from each switch's config (on SONiC,
   the `PORT` table) and compare the two ends of each link in your cabling
   plan. A script or an automation tool does this in seconds; the course's
   automation module comes back to it.
