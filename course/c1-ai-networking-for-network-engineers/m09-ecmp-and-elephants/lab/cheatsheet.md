# Cheat sheet: Lab 9: Elephants, collisions and hot links

Every command and kit prompt this lab uses, in the order you meet them. Run the commands in the codespace terminal, from the labs repository's top folder, unless a block shows a switch prompt. The lab guide has what each result means, and the [SONiC cheat sheet](../../../../docs/SONIC-CHEATSHEET.md) has the everyday switch commands.

# From Lab 6B: ECMP and why AI traffic hashes badly

The commands in [Lab 6B: ECMP and why AI traffic hashes badly](../../../../labs/04-ecmp/README.md), by its own parts.

## Lab 6B, Part 1: See the paths
On leaf1 shell:

```bash
vtysh -c 'show ip route 10.10.3.0/24'
ip route show 10.10.3.0/24
```

On leaf1 vtysh:

```bash
configure terminal
router bgp 65101
 address-family ipv4 unicast
  maximum-paths 1
end
```

On leaf1 shell:

```bash
vtysh -c 'show ip route 10.10.3.0/24'
```

On leaf1 vtysh:

```bash
configure terminal
router bgp 65101
 address-family ipv4 unicast
  maximum-paths 8
end
```

On leaf1 shell:

```bash
vtysh -c 'show ip route 10.10.3.0/24'
```

## Lab 6B, Part 2: One flow
On gpu3 shell:

```text
iperf3 -s -D
```

On leaf1 shell:

```bash
sonic-clear counters
```

On gpu1 shell:

```text
iperf3 -c 10.10.3.11 -b 100M -t 6
```

On leaf1 shell:

```bash
show interfaces counters
```

## Lab 6B, Part 3: Many flows
On leaf1 shell:

```bash
sonic-clear counters
```

On gpu1 shell:

```text
iperf3 -c 10.10.3.11 -P 16 -b 10M -t 6
```

On leaf1 shell:

```bash
show interfaces counters
```

On leaf1 shell:

```text
sysctl net.ipv4.fib_multipath_hash_policy
```

## Lab 6B, Part 4: Hash on the ports too
On leaf1 shell:

```text
sysctl -w net.ipv4.fib_multipath_hash_policy=1
sonic-clear counters
```

On gpu1 shell:

```text
iperf3 -c 10.10.3.11 -P 16 -b 10M -t 6
```

On leaf1 shell:

```bash
show interfaces counters
```

On leaf1 shell:

```bash
sonic-clear counters
```

On gpu1 shell:

```text
iperf3 -c 10.10.3.11 -b 100M -t 6
```

On leaf1 shell:

```bash
show interfaces counters
```

## Lab 6B, Part 5: Add entropy with the source port
On leaf1 shell:

```bash
sonic-clear counters
```

On gpu1 shell:

```text
for p in $(seq 40000 40015); do iperf3 -c 10.10.3.11 -u -b 5M -t 2 --cport $p >/dev/null 2>&1; done; echo done
```

On leaf1 shell:

```bash
show interfaces counters
```

# From Lab 9A: Load balancing a training job

The commands in [Lab 9A: Load balancing a training job](../../../../labs/07-load-balancing/README.md), by its own parts.

## Lab 9A, Part 1: Give the links a real speed
On codespace shell:

```bash
make links SPEED=200M
```

## Lab 9A, Part 2: An all-to-all, and where its flows went
On codespace shell:

```bash
make counters-clear
make traffic PATTERN=alltoall SIZE=150M
make counters
```

## Lab 9, Part 3: Hash policy 1 on both leaves, before the last two runs of part 2
On codespace shell:

```bash
for s in leaf1 leaf2; do docker exec clab-fabric-$s sysctl -w net.ipv4.fib_multipath_hash_policy=1; done
```

## Lab 9A, Part 3: Oversubscribe the uplinks
On codespace shell:

```bash
make links SPEED=100M LINK=spine1-leaf1
make links SPEED=100M LINK=spine2-leaf1
make links SPEED=100M LINK=spine1-leaf2
make links SPEED=100M LINK=spine2-leaf2
make traffic PATTERN=alltoall SIZE=150M
```

## Lab 9A, Part 4: Ring order decides how much crosses the spines
On codespace shell:

```bash
make counters-clear
make allreduce SIZE=200M
make counters
```

On codespace shell:

```bash
make counters-clear
make allreduce SIZE=200M RING="gpu1 gpu3 gpu2 gpu4"
make counters
```

## Lab 9A, Part 5: Put it back
On codespace shell:

```bash
make links SPEED=200M
make check
```

