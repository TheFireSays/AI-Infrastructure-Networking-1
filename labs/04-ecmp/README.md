# Lab 6B: ECMP and why AI traffic hashes badly

*Course 1 calls this Lab 6B. In this repo it's the folder `labs/04-ecmp`.*

**Time:** about 45 minutes. **Starts from:** the finished fabric (`make up`, or
your own from Lab 6A if `make check` passes).

## What

ECMP (equal-cost multipath) lets a router keep several best routes to the same
place and use them all. leaf1 has two equal paths to every other leaf, one
through each spine. For each packet it picks one by hashing fields of the
packet header, so every packet of one flow takes the same path and arrives in
order. In this lab you look at the paths, push traffic through them, read the
port counters to see which uplink each flow took, and change which header
fields go into the hash.

## Why

ECMP spreads load well when there are thousands of small flows, like web
traffic. A training job is the opposite: a handful of very large, long flows
between the same pairs of GPUs, all starting together. With so few flows, the
hash often puts two big flows on one uplink while another sits idle, and a
collective runs at the speed of its slowest flow. That's why AI fabrics care so
much about which fields go into the hash, why RoCE NICs vary the UDP source
port to add entropy, and why newer fabrics spray packets across every path.
You'll see the problem at small scale here.

## How

All commands run from the codespace terminal, or from a shell on the node the
block names (`docker exec -it clab-fabric-leaf1 bash`).

### Part 1: See the paths

<!-- on: leaf1 shell -->
```
vtysh -c 'show ip route 10.10.3.0/24'
ip route show 10.10.3.0/24
```

The first is FRR's view: two next hops, one through spine1 on `Ethernet0` and
one through spine2 on `Ethernet4`. The second is the same route in the Linux
kernel, where this virtual switch does its forwarding: one route with two
`nexthop` lines.

ECMP is a BGP setting. `maximum-paths` says how many equal routes BGP may
install. Set it to 1 and look again:

<!-- on: leaf1 vtysh -->
```
configure terminal
router bgp 65101
 address-family ipv4 unicast
  maximum-paths 1
end
```

<!-- on: leaf1 shell -->
```
vtysh -c 'show ip route 10.10.3.0/24'
```

One next hop. Half the fabric's bandwidth from leaf1 is now unused. Put it
back:

<!-- on: leaf1 vtysh -->
```
configure terminal
router bgp 65101
 address-family ipv4 unicast
  maximum-paths 8
end
```

<!-- on: leaf1 shell -->
```
vtysh -c 'show ip route 10.10.3.0/24'
```

### Part 2: One flow

Start a traffic receiver on gpu3. `iperf3` is a traffic generator: the server
waits, the client sends as fast as you tell it.

<!-- on: gpu3 shell -->
```
iperf3 -s -D
```

`-D` runs it in the background. Now zero leaf1's port counters, send one TCP
flow from gpu1 to gpu3 at 100 Mbit/s for 6 seconds, and read the counters:

<!-- on: leaf1 shell -->
```
sonic-clear counters
```

<!-- on: gpu1 shell -->
```
iperf3 -c 10.10.3.11 -b 100M -t 6
```

<!-- on: leaf1 shell -->
```
show interfaces counters
```

Look at `TX_OK` (packets sent) on `Ethernet0` and `Ethernet4`, leaf1's two
uplinks. One of them carried the whole flow, and the other close to nothing.
Which one depends on the hash, so yours may be either.

### Part 3: Many flows

Before you run it, predict:

1. With 16 TCP flows from gpu1 to gpu3 at once, how will they split across
   the two uplinks?

<!-- on: leaf1 shell -->
```
sonic-clear counters
```

<!-- on: gpu1 shell -->
```
iperf3 -c 10.10.3.11 -P 16 -b 10M -t 6
```

<!-- on: leaf1 shell -->
```
show interfaces counters
```

`-P 16` opens 16 parallel flows. They still all go one way. Look at the
switch's hash setting:

<!-- on: leaf1 shell -->
```
sysctl net.ipv4.fib_multipath_hash_policy
```

Policy `0` hashes only the source and destination IP addresses. Every flow
from gpu1 to gpu3 has the same two addresses, so every flow gets the same
answer. This is what a few GPU pairs with a lot to say look like to an L3 hash.

### Part 4: Hash on the ports too

Policy `1` hashes the 5-tuple: addresses, protocol, and the TCP or UDP source
and destination ports. Each flow has its own source port, so each gets its own
hash.

<!-- on: leaf1 shell -->
```
sysctl -w net.ipv4.fib_multipath_hash_policy=1
sonic-clear counters
```

<!-- on: gpu1 shell -->
```
iperf3 -c 10.10.3.11 -P 16 -b 10M -t 6
```

<!-- on: leaf1 shell -->
```
show interfaces counters
```

Both uplinks carry traffic now. The split is rarely even: 16 flows hashed onto
2 links land like 16 coin tosses.

2. Run one flow again with the new hash. Will it use both uplinks?

<!-- on: leaf1 shell -->
```
sonic-clear counters
```

<!-- on: gpu1 shell -->
```
iperf3 -c 10.10.3.11 -b 100M -t 6
```

<!-- on: leaf1 shell -->
```
show interfaces counters
```

No. One flow is one hash result, however good the hash.

Look at `RX_OK` too. The replies (TCP acknowledgements) from gpu3 come back
into leaf1 on an uplink, and that uplink was picked by leaf2's hash, not
leaf1's. The two directions of one flow can take different spines. That's
normal in a Clos fabric, and worth remembering when you capture packets on
one spine and see only half a conversation.

On a hardware SONiC switch, the ASIC does the hashing, and you choose its
fields with `config switch-hash global ecmp-hash` (try `show switch-hash
capabilities` on leaf1 to see the fields this image lists). This virtual
switch forwards in the Linux kernel, so the kernel setting is the one that
counts here. The idea is the same.

### Part 5: Add entropy with the source port

RDMA over Ethernet (RoCE v2) sends every flow to the same UDP destination port,
4791. What a NIC can change is the UDP source port. Here you play the NIC: send
16 short UDP flows to gpu3, each from its own source port, one after another.

<!-- on: leaf1 shell -->
```
sonic-clear counters
```

<!-- on: gpu1 shell -->
```
for p in $(seq 40000 40015); do iperf3 -c 10.10.3.11 -u -b 5M -t 2 --cport $p >/dev/null 2>&1; done; echo done
```

<!-- on: leaf1 shell -->
```
show interfaces counters
```

Same two hosts, same destination, and still both uplinks carry traffic,
because each source port hashes differently. That only works because leaf1
now hashes the ports (Part 4). Under policy 0 every one of these flows would
take the same uplink.

### Start over

`make reset` rebuilds the fabric with the L3 hash and `maximum-paths 8`.

## Check yourself

1. Why does ECMP hash per flow instead of sending packets round-robin?
2. A job has 8 GPUs on leaf1 each sending one large RDMA flow to a GPU on
   leaf2, through 2 uplinks. With a good 5-tuple hash, what's the chance that
   all 8 land on one uplink? How often do they split evenly, 4 and 4?
3. RoCE v2 carries RDMA inside UDP to destination port 4791. Why does the NIC
   vary the UDP source port?

Answers:

1. Packets of one flow sent down different paths can arrive out of order, and
   TCP and most RDMA NICs treat reordering as loss and slow down. Hashing the
   flow keeps its packets on one path, in order. Packet spraying gets around
   this only with NICs built to reorder.
2. 2 in 256 (both "all on spine1" and "all on spine2"), under 1%. But an even 4
   and 4 split happens in only 70 of 256 layouts, about 27%. The rest leave one
   uplink with 5 or more flows, so the job runs slower than the fabric could.
3. Every RoCE flow has the same destination port, so without varying the
   source port, flows between the same two NICs would all hash alike. The
   source port is the NIC's way to add entropy to the switch's 5-tuple hash.

Answers to the questions in the parts:

1. Part 3: all on one uplink, with the L3 hash, because they share both IP
   addresses.
2. Part 4: no. A flow's packets all hash the same way.
