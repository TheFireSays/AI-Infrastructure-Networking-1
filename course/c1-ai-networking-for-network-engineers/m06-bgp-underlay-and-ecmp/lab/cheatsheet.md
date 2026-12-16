# Cheat sheet: Lab 6: Build the underlay and turn on ECMP

Every command and kit prompt this lab uses, in the order you meet them. Run the commands in the codespace terminal, from the labs repository's top folder, unless a block shows a switch prompt. The lab guide has what each result means, and the [SONiC cheat sheet](../../../../docs/SONIC-CHEATSHEET.md) has the everyday switch commands.

## Part 1: Look at a finished underlay
On codespace shell:

```bash
make up
make check
docker exec clab-fabric-leaf1 vtysh -c 'show bgp summary'
docker exec clab-fabric-leaf1 vtysh -c 'show ip bgp 10.10.3.0/24'
```

## Part 3: Finish and prove the fabric
On codespace shell:

```bash
make check
make pingmesh
docker exec clab-fabric-gpu1 traceroute -n 10.10.3.11
```

## Part 5: Find a broken session
On codespace shell:

```bash
make break TICKET=1
```

# From Lab 6A: Build the fabric yourself

The commands in [Lab 6A: Build the fabric yourself](../../../../labs/01-build-the-fabric/README.md), by its own parts.

## Lab 6A, Part 1: Start with empty switches
```bash
make blank
make check
```

```bash
docker exec -it clab-fabric-leaf1 bash
show interfaces status
show ip interfaces
```

## Lab 6A, Part 2: Configure leaf1, step by step
On leaf1 shell:

```bash
config loopback add Loopback0
config interface ip add Loopback0 10.255.0.11/32
config interface ip add Ethernet0 10.0.1.1/31
config interface ip add Ethernet4 10.0.2.1/31
config interface ip add Ethernet8 10.10.1.1/24
config interface ip add Ethernet12 10.10.2.1/24
```

On leaf1 shell:

```bash
config interface startup Ethernet0
config interface startup Ethernet4
config interface startup Ethernet8
config interface startup Ethernet12
```

```bash
ping -c 3 10.10.1.11
ping -c 3 10.0.1.0
```

On leaf1 vtysh:

```bash
configure terminal
router bgp 65101
 bgp router-id 10.255.0.11
 no bgp ebgp-requires-policy
 neighbor 10.0.1.0 remote-as 65100
 neighbor 10.0.1.0 description spine1
 neighbor 10.0.2.0 remote-as 65100
 neighbor 10.0.2.0 description spine2
 address-family ipv4 unicast
  network 10.255.0.11/32
  network 10.10.1.0/24
  network 10.10.2.0/24
  maximum-paths 8
 exit-address-family
end
write memory
```

```bash
show bgp summary
```

On leaf1 shell:

```bash
config save -y
```

## Lab 6A, Part 3: Configure spine1 on your own
```bash
vtysh -c 'show ip route 10.10.1.0/24'
```

## Lab 6A, Part 4: spine2 and leaf2
```bash
make check
```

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

