# Cheat sheet: Lab 7: MTU, BFD and a gray link

Every command and kit prompt this lab uses, in the order you meet them. Run the commands in the codespace terminal, from the labs repository's top folder, unless a block shows a switch prompt. The lab guide has what each result means, and the [SONiC cheat sheet](../../../../docs/SONIC-CHEATSHEET.md) has the everyday switch commands.

## Part 4: A gray link
On codespace shell:

```bash
make links LOSS=3 LINK=spine2-leaf1
make check
make pingmesh
make pingmesh COUNT=300
```

On leaf1 shell:

```bash
vtysh -c 'show bfd peers brief'
```

On codespace shell:

```bash
make links LOSS=0 LINK=spine2-leaf1
make reset
```

# From Lab 7A: MTU, jumbo frames and path MTU discovery

The commands in [Lab 7A: MTU, jumbo frames and path MTU discovery](../../../../labs/02-mtu/README.md), by its own parts.

## Lab 7A, Part 1: Measure the fabric
On gpu1 shell:

```bash
ip link show eth1
```

On leaf1 shell:

```bash
show interfaces status Ethernet0
show interfaces status Ethernet8
```

On gpu1 shell:

```bash
ping -c 2 -M do -s 8972 10.10.3.11
ping -c 2 -M do -s 8973 10.10.3.11
```

## Lab 7A, Part 2: Shrink one port, watch the host find out
On leaf2 shell:

```bash
config interface mtu Ethernet8 1500
show interfaces status Ethernet8
```

On gpu3 shell:

```bash
ip link set eth1 mtu 1500
```

On gpu1 shell:

```bash
ping -c 3 -M do -s 8972 10.10.3.11
```

On gpu1 shell:

```bash
ip route get 10.10.3.11
tracepath -n 10.10.3.11
```

On gpu1 shell:

```bash
ip route flush cache
ping -c 3 -M dont -s 8972 10.10.3.11
```

On leaf2 shell:

```bash
config interface mtu Ethernet8 9100
```

On gpu3 shell:

```bash
ip link set eth1 mtu 9000
```

## Lab 7A, Part 3: Two ends that disagree
On leaf1 shell:

```bash
config interface mtu Ethernet0 1500
```

On leaf1 shell:

```bash
vtysh -c 'show bgp summary'
ping -c 2 -M do -s 1472 10.0.1.0
```

On spine1 shell:

```bash
ping -c 3 -M do -s 4000 10.0.1.1
```

## Lab 7A, Part 4: Find it like an operator
On leaf1 shell:

```bash
show interfaces status Ethernet0
```

On spine1 shell:

```bash
show interfaces status Ethernet0
```

On leaf1 shell:

```bash
config interface mtu Ethernet0 9100
```

# From Lab 7B: Fast failure detection with BFD

The commands in [Lab 7B: Fast failure detection with BFD](../../../../labs/03-bfd/README.md), by its own parts.

## Lab 7B, Part 1: Break a link the quiet way
On codespace shell:

```bash
make pingmesh
```

On codespace shell:

```bash
sudo containerlab tools netem set -n clab-fabric-leaf1 -i eth2 --loss 100
sudo containerlab tools netem set -n clab-fabric-spine2 -i eth1 --loss 100
make pingmesh
```

On leaf1 shell:

```bash
show interfaces status Ethernet4
vtysh -c 'show bgp summary'
vtysh -c 'show ip route 10.10.3.0/24'
vtysh -c 'show bgp neighbors 10.0.2.0' | grep -i 'hold time'
```

On codespace shell:

```bash
sudo containerlab tools netem set -n clab-fabric-leaf1 -i eth2 --loss 0
sudo containerlab tools netem set -n clab-fabric-spine2 -i eth1 --loss 0
```

## Lab 7B, Part 2: Turn on BFD
On leaf1 shell:

```text
ps -eo args | grep -E 'frr/(bgpd|bfdd)' | grep -v grep
/usr/lib/frr/bfdd -A 127.0.0.1 -d
```

On leaf2 shell:

```text
/usr/lib/frr/bfdd -A 127.0.0.1 -d
```

On spine1 shell:

```text
/usr/lib/frr/bfdd -A 127.0.0.1 -d
```

On spine2 shell:

```text
/usr/lib/frr/bfdd -A 127.0.0.1 -d
```

On leaf1 vtysh:

```bash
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

On leaf2 vtysh:

```bash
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

On spine1 vtysh:

```bash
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

On spine2 vtysh:

```bash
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

On leaf1 shell:

```bash
vtysh -c 'show bfd peers brief'
vtysh -c 'show bgp neighbors 10.0.2.0' | grep -A3 'BFD:'
```

## Lab 7B, Part 3: Break it again
On codespace shell:

```bash
sudo containerlab tools netem set -n clab-fabric-leaf1 -i eth2 --loss 100
sudo containerlab tools netem set -n clab-fabric-spine2 -i eth1 --loss 100
```

On leaf1 shell:

```bash
vtysh -c 'show bfd peers brief'
vtysh -c 'show bgp summary'
vtysh -c 'show ip route 10.10.3.0/24'
```

On codespace shell:

```bash
make pingmesh
```

## Lab 7B, Part 4: Repair, and watch it come back
On codespace shell:

```bash
sudo containerlab tools netem set -n clab-fabric-leaf1 -i eth2 --loss 0
sudo containerlab tools netem set -n clab-fabric-spine2 -i eth1 --loss 0
```

On leaf1 shell:

```bash
vtysh -c 'show bfd peers brief'
vtysh -c 'show bgp summary'
vtysh -c 'show ip route 10.10.3.0/24'
```

