# Cheat sheet: Lab 5: Topologies and sizing

Every command and kit prompt this lab uses, in the order you meet them. Run the commands in the codespace terminal, from the labs repository's top folder, unless a block shows a switch prompt. The lab guide has what each result means, and the [SONiC cheat sheet](../../../../docs/SONIC-CHEATSHEET.md) has the everyday switch commands.

## Part 1: Name the tiers on your fabric
On codespace shell:

```bash
make up
make check
```

On codespace shell:

```bash
docker exec clab-fabric-leaf1 vtysh -c 'show ip route 10.10.3.0/24'
docker exec clab-fabric-gpu1 traceroute -n 10.10.3.11
```

On codespace shell:

```bash
docker exec clab-fabric-leaf1 config interface shutdown Ethernet0
sleep 5
docker exec clab-fabric-leaf1 vtysh -c 'show ip route 10.10.3.0/24'
docker exec clab-fabric-leaf1 config interface startup Ethernet0
```

## Part 2: The radix table
```text
Using the ai-net-math skill: size a 1:1 fat-tree for 4,096 hosts at 800G on a 51.2 Tb/s switch.
Give tiers, leaves, spines, super-spines, total switches and switch-to-switch transceivers (2 per link).
```

## Part 5: Oversubscription by hand
On codespace shell:

```bash
make links SPEED=200M
make links SPEED=100M LINK=spine1-leaf1
make links SPEED=100M LINK=spine2-leaf1
make links
make traffic PATTERN=alltoall SIZE=150M
```

On codespace shell:

```bash
make links SPEED=200M
make links SPEED=off
```

## Part 7: The address and ASN plan
On codespace shell:

```bash
docker exec clab-fabric-leaf1 show ip interfaces
docker exec clab-fabric-leaf1 ip -br addr show Loopback0
docker exec clab-fabric-leaf1 vtysh -c 'show ip bgp summary'
```

