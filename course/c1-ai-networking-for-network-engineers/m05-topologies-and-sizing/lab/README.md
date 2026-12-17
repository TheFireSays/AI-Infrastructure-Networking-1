# Lab 5: Topologies and sizing

**Time:** about 2 hours. **Needs:** your lab codespace with the fabric up (parts 1 and 5), and your AI calculator kit or the [manual worksheet](../../m00-start-here/lab/manual-worksheet.md) (parts 2 to 7).

Most of this lab is paper. The lab fabric is two tiers, so three tiers, planes and rails are worked on the worksheet. The two fabric parts show the same ideas on real switches. Do every worksheet answer first with the kit, then check the one number marked **by hand** yourself. The answer key is at the end.

## What

You'll name the tiers of the running fabric, fill in the radix table, size fabrics past two tiers, compare planes and rails, work oversubscription by hand and then feel it on the fabric, choose a design for three cluster sizes, and write the address and ASN plan you'll build in module 6.

## Why

A design review asks three things: does it fit, what does it cost, and what breaks when one switch dies. This lab is those three questions, asked of every shape in the module.

## How

### Part 1: Name the tiers on your fabric

Start the fabric if it isn't running:

<!-- on: codespace shell -->
```
make up
make check
```

Look at leaf1's route to gpu3's subnet, and trace the path from gpu1:

<!-- on: codespace shell -->
```
docker exec clab-fabric-leaf1 vtysh -c 'show ip route 10.10.3.0/24'
docker exec clab-fabric-gpu1 traceroute -n 10.10.3.11
```

Answer:

1. How many tiers does the fabric have? How many stages, counted the RFC 7938 way?
2. How many equal-cost next hops does leaf1 have to 10.10.3.0/24, and why that number?
3. How many switches does the traceroute cross? Which are they?

Now take one spine out of leaf1's view and look again:

<!-- on: codespace shell -->
```
docker exec clab-fabric-leaf1 config interface shutdown Ethernet0
sleep 5
docker exec clab-fabric-leaf1 vtysh -c 'show ip route 10.10.3.0/24'
docker exec clab-fabric-leaf1 config interface startup Ethernet0
```

4. How many next hops are left, and what fraction of leaf1's capacity to the other rack did you lose?

### Part 2: The radix table

Fill in the table. Ask the kit, then check the 51.2T, 400G row **by hand**.

| Chip | Port speed | Radix (k) | Two tiers at 1:1 (k²/2) |
| --- | --- | --- | --- |
| 51.2 Tb/s | 100G | | |
| 51.2 Tb/s | 200G | | |
| 51.2 Tb/s | 400G | | |
| 51.2 Tb/s | 800G | | |
| 51.2 Tb/s | 1.6T | | |
| 102.4 Tb/s | 400G | | |
| 102.4 Tb/s | 800G | | |
| 102.4 Tb/s | 1.6T | | |

5. Size 4,096 GPUs at 400G on the 51.2T chip: leaves, spines, total switches, switch-to-switch transceivers.
6. Size the same 4,096 GPUs at 800G on the same chip. How many tiers, how many switches?

A prompt that works:

```
Using the ai-net-math skill: size a 1:1 fat-tree for 4,096 hosts at 800G on a 51.2 Tb/s switch.
Give tiers, leaves, spines, super-spines, total switches and switch-to-switch transceivers (2 per link).
```

### Part 3: Past two tiers

For the three-tier design from question 6, fill in what each failure takes out:

| Failure | What it takes out |
| --- | --- |
| One super-spine | |
| One spine in a pod | |
| One leaf | |
| Every spine in one pod | |

7. A job has 512 GPUs. Where should the scheduler put them, and why?

### Part 4: Planes and rails

Size 131,072 GPUs at 800G per GPU on a 51.2T chip, split into planes. Check the eight-plane switch count **by hand** (two tiers: 3 × hosts ÷ k per plane).

| Planes | Port per plane | Radix | Tiers | Switches, all planes | One leaf lost costs |
| --- | --- | --- | --- | --- | --- |
| 1 | 800G | | | | |
| 2 | 400G | | | | |
| 4 | 200G | | | | |
| 8 | 100G | | | | |

Rail-only, 8 GPUs per server, radix 128 (400G):

| GPUs | One fabric: tiers, switches | Rail-only: GPUs per rail, tiers, switches |
| --- | --- | --- |
| 4,096 | | |
| 32,768 | | |
| 65,536 | | |

8. When does rail-only save switches? Say it in one sentence.

### Part 5: Oversubscription by hand

All by hand; check with the kit afterwards.

9. A 64-port leaf, all 400G, has 48 ports down and 16 up. What's its ratio, and what does each GPU get when every GPU sends across the spines at once?
10. That leaf sits under spines that are also 3:1 to a super-spine tier. What does a GPU get for traffic that crosses both?
11. What is full bisection bandwidth for 4,096 GPUs at 400G? What is it if every leaf is 3:1?

Now make your own fabric 2:1. Shape every link to 200 Mbit/s, then slow leaf1's two uplinks to 100 Mbit/s. leaf1 has two hosts at 200 down and two uplinks at 100 up: 2:1.

<!-- on: codespace shell -->
```
make links SPEED=200M
make links SPEED=100M LINK=spine1-leaf1
make links SPEED=100M LINK=spine2-leaf1
make links
make traffic PATTERN=alltoall SIZE=150M
```

12. In the flow log, compare gpu1 to gpu2 (same leaf) with gpu1 to gpu3 and gpu1 to gpu4 (across the spines). Which are slower, and by about how much?
13. Which flow set the time for the whole pattern?

Put the links back:

<!-- on: codespace shell -->
```
make links SPEED=200M
make links SPEED=off
```

### Part 6: Choose a fabric for three clusters

Every GPU has a 400G NIC; the switch is 51.2T. For each size, use the kit to size every design that applies, check one number **by hand**, then write two sentences: which design, and why.

| GPUs | Two tiers | Three tiers | Four 100G planes | Rail-only (8 per server) | Your choice and why |
| --- | --- | --- | --- | --- | --- |
| 512 | | n/a | | | |
| 8,192 | | | | | |
| 32,768 | n/a | | | | |

14. Which published design from section 5.9 is closest to your 32,768-GPU choice?
15. In your 8,192-GPU fabric, each GPU's leaf is in another rack within 50 m, and the spines are in another hall about 400 m away. Using section 5.8, pick an optic and connector for the GPU-to-leaf link and for the leaf-to-spine link. How many transceivers does one GPU add at 1:1?

### Part 7: The address and ASN plan

First the lab fabric. Fill in the plan from memory of section 5.10, then check it against the running switches:

| Switch | AS | Loopback0 | Ethernet0 | Ethernet4 | Ethernet8 | Ethernet12 |
| --- | --- | --- | --- | --- | --- | --- |
| spine1 | | | to leaf1 | to leaf2 | | |
| spine2 | | | to leaf1 | to leaf2 | | |
| leaf1 | | | to spine1 | to spine2 | to gpu1 | to gpu2 |
| leaf2 | | | to spine1 | to spine2 | to gpu3 | to gpu4 |

<!-- on: codespace shell -->
```
docker exec clab-fabric-leaf1 show ip interfaces
docker exec clab-fabric-leaf1 ip -br addr show Loopback0
docker exec clab-fabric-leaf1 vtysh -c 'show ip bgp summary'
```

On this SONiC image `show ip interfaces` leaves out Loopback0, so the second command shows it. The BGP router ID in the summary is the same address.

Then the 512-GPU fabric from part 6 (8 leaves, 4 spines, 64 GPUs per leaf):

16. How many leaf-to-spine links, and what's the smallest block that holds their /31s? Pick the block.
17. What block holds the 12 loopbacks?
18. Which ASNs do the spines and the leaves get?
19. Give each leaf a subnet big enough for 64 GPUs plus its own gateway address. What size is each, and what block holds all eight?

Module 6 starts from four blank switches and the lab fabric's plan.

## Check yourself

- You can say "two tiers, three stages" and know you said the same thing twice.
- You can size any fabric from a chip and a port speed, and say when it needs a third tier.
- You can say what one leaf, spine or super-spine failure costs in each design.

## Answer key

**Part 1.** 1: two tiers; three stages. 2: two, one per spine (Ethernet0 via 10.0.1.0 and Ethernet4 via 10.0.2.0). 3: three switches: leaf1, a spine, leaf2 (traceroute shows the leaf1 gateway, a spine address and leaf2). 4: one; half of leaf1's capacity to the other rack.

**Part 2.**

| Chip | Port speed | Radix | Two tiers |
| --- | --- | --- | --- |
| 51.2T | 100G | 512 | 131,072 |
| 51.2T | 200G | 256 | 32,768 |
| 51.2T | 400G | 128 | 8,192 |
| 51.2T | 800G | 64 | 2,048 |
| 51.2T | 1.6T | 32 | 512 |
| 102.4T | 400G | 256 | 32,768 |
| 102.4T | 800G | 128 | 8,192 |
| 102.4T | 1.6T | 64 | 2,048 |

5: 64 leaves (64 down, 64 up each), 32 spines, 96 switches, 4,096 links, 8,192 transceivers. 6: three tiers; 4 pods of 1,024 (32 leaves, 32 spines each), 64 super-spines; 320 switches; 8,192 links, 16,384 transceivers.

**Part 3.** One super-spine: cross-pod traffic loses 1/64, about 1.6%. One spine: the 32 leaves in that pod lose 1/32 of their uplinks, about 3.1%. One leaf: its 32 GPUs lose the network. Every spine in a pod: that pod's 1,024 GPUs reach only their own leaf; jobs spanning the pod stop. 7: inside one pod of 1,024, so its traffic never climbs to the super-spines.

**Part 4.**

| Planes | Port | Radix | Tiers | Switches | One leaf lost costs |
| --- | --- | --- | --- | --- | --- |
| 1 | 800G | 64 | 4 | 14,336 | 32 GPUs lose the network |
| 2 | 400G | 128 | 3 | 10,240 | 64 GPUs lose 400G of 800G |
| 4 | 200G | 256 | 3 | 10,240 | 128 GPUs lose 200G of 800G |
| 8 | 100G | 512 | 2 | 6,144 | 256 GPUs lose 100G of 800G |

By hand, eight planes: 3 × 131,072 ÷ 512 = 768 per plane, × 8 = 6,144. Switch totals use 3H/k for two tiers, 5H/k for three and 7H/k for four, at 1:1.

| GPUs | One fabric | Rail-only |
| --- | --- | --- |
| 4,096 | 2 tiers, 96 | 512 per rail, 2 tiers, 96 |
| 32,768 | 3 tiers, 1,280 | 4,096 per rail, 2 tiers, 768 |
| 65,536 | 3 tiers, 2,560 | 8,192 per rail, 2 tiers, 1,536 |

8: when each rail fits in fewer tiers than the whole cluster would.

**Part 5.** 9: 3:1; about 133 Gb/s. 10: 9:1; about 44 Gb/s. 11: 819.2 Tb/s; about 273.1 Tb/s at 3:1. 12: the cross-leaf flows are slower. In our test runs the same-leaf flows ran at about 95 to 140 Mbit/s and the cross-leaf flows at about 30 to 70, so roughly a third to a half of the speed; the whole pattern took about 12 to 15 s against about 9 s with every link at 200. Your numbers will differ a little from run to run. 13: a cross-leaf flow, into or out of leaf1's rack.

**Part 6.** 512: two tiers, 8 leaves, 4 spines, 12 switches; nothing else is needed. 8,192: two tiers, 128 leaves, 64 spines, 192 switches, full at day one; choose bigger chips, planes or a three-tier design now if the cluster will grow. 32,768: three tiers 1,280 switches and 5 hops; four 100G planes 768 and 3 hops, if the NICs and transport support planes; rail-only 768 and 3 hops, if the servers can change rails over scale-up. Any choice with a stated cost is a good answer. 14: four planes is closest to DeepSeek, OpenAI and Meta's newer design; three tiers with pod-aware placement is closest to Meta's 2024 zones. 15: GPU to leaf at 50 m: SR on multimode (100 m) or DR on single-mode (500 m); DR keeps one fiber type end to end. Leaf to spine at 400 m: DR4 on MPO-12 (500 m), or FR4 on duplex LC (2 km) if the halls are joined by duplex fiber; SR is too short. Four transceivers: one at each end of its own link, and one at each end of the leaf uplink it fills.

**Part 7.** The lab plan:

| Switch | AS | Loopback0 | Ethernet0 | Ethernet4 | Ethernet8 | Ethernet12 |
| --- | --- | --- | --- | --- | --- | --- |
| spine1 | 65100 | 10.255.0.1/32 | 10.0.1.0/31 | 10.0.1.2/31 | | |
| spine2 | 65100 | 10.255.0.2/32 | 10.0.2.0/31 | 10.0.2.2/31 | | |
| leaf1 | 65101 | 10.255.0.11/32 | 10.0.1.1/31 | 10.0.2.1/31 | 10.10.1.1/24 | 10.10.2.1/24 |
| leaf2 | 65102 | 10.255.0.12/32 | 10.0.1.3/31 | 10.0.2.3/31 | 10.10.3.1/24 | 10.10.4.1/24 |

16: 32 links, 64 addresses: a /26, for example 10.0.0.0/26. 17: a /28 holds 16, for example 10.255.0.0/28. 18: spines 65100; leaves 65101 to 65108. 19: 65 addresses need a /25 per leaf; eight /25s are a /22, for example 10.10.0.0/22. A design with a /31 per GPU NIC is also correct: 512 × 2 = 1,024 addresses, also a /22.
