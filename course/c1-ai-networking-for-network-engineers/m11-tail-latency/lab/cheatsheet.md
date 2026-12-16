# Cheat sheet: Lab 11: Tails, stragglers and a gray link

Every command and kit prompt this lab uses, in the order you meet them. Run the commands in the codespace terminal, from the labs repository's top folder, unless a block shows a switch prompt. The lab guide has what each result means, and the [SONiC cheat sheet](../../../../docs/SONIC-CHEATSHEET.md) has the everyday switch commands.

## Part 1: Your fabric's tail
On codespace shell:

```bash
make links SPEED=200M
docker exec clab-fabric-gpu1 ping -c 1000 -i 0.01 -q 10.10.3.11
docker exec clab-fabric-gpu1 ping -c 1000 -i 0.01 10.10.3.11 | grep -o 'time=[0-9.]*' | cut -d= -f2 > rtt.txt
```

# From Lab 11A: Find and drain a gray link

The commands in [Lab 11A: Find and drain a gray link](../../../../labs/09-gray-link/README.md), by its own parts.

## Lab 11A, Part 1: A healthy baseline
On codespace shell:

```bash
make links SPEED=200M
make allreduce SIZE=200M
```

## Lab 11A, Part 2: Something breaks
On codespace shell:

```bash
make break TICKET=3
```

## Lab 11A, Part 3: Measure from the edge
On codespace shell:

```bash
make allreduce SIZE=200M
make check
make pingmesh
```

On codespace shell:

```bash
make pingmesh COUNT=300
```

## Lab 11A, Part 4: Narrow it down by path
On codespace shell:

```bash
docker exec clab-fabric-gpu1 traceroute -n -q 1 10.10.3.11
docker exec clab-fabric-gpu1 traceroute -n -q 1 10.10.4.11
docker exec clab-fabric-gpu3 traceroute -n -q 1 10.10.1.11
```

## Lab 11A, Part 5: Confirm on the box
On codespace shell:

```bash
make counters
```

## Lab 11A, Part 6: Drain it
On the leaf at your end of the link (`docker exec -it clab-fabric-leaf2 bash`; this example is leaf2 toward spine1):

```bash
vtysh -c "configure terminal" -c "router bgp 65102" -c "neighbor 10.0.1.2 shutdown"
config interface shutdown Ethernet0
show ip route 10.10.1.0/24
```

On codespace shell:

```bash
make allreduce SIZE=200M
```

## Lab 11A, Part 7: Repair and return to service
On codespace shell (use the link you found):

```bash
make links LOSS=0 LINK=spine1-leaf2
```

On the same leaf:

```bash
config interface startup Ethernet0
vtysh -c "configure terminal" -c "router bgp 65102" -c "no neighbor 10.0.1.2 shutdown"
```

On codespace shell:

```bash
make pingmesh COUNT=300
make grade
```

