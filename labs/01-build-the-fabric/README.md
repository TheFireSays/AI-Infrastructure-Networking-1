# Lab 6A: Build the fabric yourself

*Course 1 calls this Lab 6A. In this repo it's the folder `labs/01-build-the-fabric`.*

**Time:** about 75 minutes

## What

In lab 00 the switches came up configured. This time they come up empty: every
port is down, nothing has an address and BGP has no neighbors. You'll configure
all four switches from an address plan until `make check` passes. You configure
leaf1 step by step with this page, then do spine1, spine2 and leaf2 on your own.

## Why

Reading a working fabric is one skill. Building one is the skill the rest of
the course leans on: later labs have you add buffer, PFC and ECN settings to
these same switches, and you'll only trust what you've set up by hand. Building
it also shows you where the dependencies are: a BGP session needs both ends,
and both ends need their addresses and their ports up first.

## How

### The plan

Every leaf peers with every spine over a /31, the smallest subnet that holds
two addresses. Each GPU host has a /24 on its leaf. Each switch also has a
loopback, a /32 that names the switch and doesn't depend on any one port.

| Switch | AS | Loopback0 | Ethernet0 | Ethernet4 | Ethernet8 | Ethernet12 |
| --- | --- | --- | --- | --- | --- | --- |
| spine1 | 65100 | 10.255.0.1/32 | 10.0.1.0/31 to leaf1 | 10.0.1.2/31 to leaf2 | | |
| spine2 | 65100 | 10.255.0.2/32 | 10.0.2.0/31 to leaf1 | 10.0.2.2/31 to leaf2 | | |
| leaf1 | 65101 | 10.255.0.11/32 | 10.0.1.1/31 to spine1 | 10.0.2.1/31 to spine2 | 10.10.1.1/24 to gpu1 | 10.10.2.1/24 to gpu2 |
| leaf2 | 65102 | 10.255.0.12/32 | 10.0.1.3/31 to spine1 | 10.0.2.3/31 to spine2 | 10.10.3.1/24 to gpu3 | 10.10.4.1/24 to gpu4 |

The GPU hosts are already set up: gpu1 is 10.10.1.11, gpu2 10.10.2.11, gpu3
10.10.3.11 and gpu4 10.10.4.11, each with its leaf as the gateway.

Both spines share AS 65100 and each leaf has its own AS. That's the usual
pattern for BGP in a data center fabric (RFC 7938): the spines never peer with
each other, and a leaf never learns a route back through the leaf it came from.

### Part 1: Start with empty switches

```
make blank
make check
```

Before you read the output: which checks do you expect to fail? Write down
your guess, then look. (Every one should fail. Nothing is configured yet.)

Get onto leaf1 and look at the empty switch:

```
docker exec -it clab-fabric-leaf1 bash
show interfaces status
show ip interfaces
```

1. What's the `Admin` state of each port? SONiC starts ports admin down.
2. Which addresses does `show ip interfaces` list? (Only the management port,
   eth0, which the lab uses to reach the switch.)

### Part 2: Configure leaf1, step by step

Stay on leaf1. First the loopback and the port addresses, from leaf1's row of
the plan:

<!-- on: leaf1 shell -->
```
config loopback add Loopback0
config interface ip add Loopback0 10.255.0.11/32
config interface ip add Ethernet0 10.0.1.1/31
config interface ip add Ethernet4 10.0.2.1/31
config interface ip add Ethernet8 10.10.1.1/24
config interface ip add Ethernet12 10.10.2.1/24
```

Then bring the ports up:

<!-- on: leaf1 shell -->
```
config interface startup Ethernet0
config interface startup Ethernet4
config interface startup Ethernet8
config interface startup Ethernet12
```

Check your work: `show ip interfaces` should now list the four port addresses
(this image leaves Loopback0 out; `ip -br addr show Loopback0` shows it), and
`show interfaces status` should show the four ports `up` in both the Oper and
Admin columns. Then try the host and a spine:

```
ping -c 3 10.10.1.11
ping -c 3 10.0.1.0
```

3. Predict first: which ping works, and why does the other fail?

Now BGP. SONiC runs BGP in FRR, which has its own shell, `vtysh`, with
commands like most router CLIs. Start it with `vtysh`, then type:

<!-- on: leaf1 vtysh -->
```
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

What each line does:

- `router bgp 65101` starts BGP in leaf1's AS, and `bgp router-id` names it with its loopback address.
- `no bgp ebgp-requires-policy`: FRR won't send or accept routes on an eBGP session without a route policy unless you say so. A production fabric writes the policies; this lab skips them.
- `neighbor ... remote-as 65100`: one line per spine, using the spine's address on the shared /31.
- `network`: the prefixes leaf1 announces, its loopback and its two GPU subnets. FRR only announces a `network` that's already in the routing table, which is why the addresses came first.
- `maximum-paths 8` lets leaf1 install more than one equal-cost path to the same prefix. That's ECMP.
- `write memory` saves FRR's configuration. It prints a warning about `watchfrr` and file permissions. On this lab image that's expected and harmless; look for `[OK]` at the end.

Still in `vtysh`, look at the sessions:

```
show bgp summary
```

4. What state are the two neighbors in, and why? (The spines have no
   addresses yet. A state of `Active` or `Connect` means leaf1 is trying.)

Leave `vtysh` with `exit`. Save SONiC's own configuration, the addresses and
port states, so a reload keeps them:

<!-- on: leaf1 shell -->
```
config save -y
```

There are two saves because there are two configurations: SONiC keeps ports
and addresses in its config database (`/etc/sonic/config_db.json`), and FRR
keeps BGP in its own file. `config save` writes the first, `write memory` the
second.

### Part 3: Configure spine1 on your own

Leave leaf1 (`exit`) and get onto spine1 (`docker exec -it clab-fabric-spine1 bash`).
Use spine1's row of the plan and leaf1's steps as your pattern:

1. The loopback and the two port addresses.
2. `config interface startup` for Ethernet0 and Ethernet4.
3. BGP in AS 65100, with leaf1 and leaf2 as neighbors. Which addresses do you
   use for them? (The leaves' ends of spine1's two /31s.)
4. Announce only spine1's loopback. A spine has no hosts of its own.
5. `write memory` in `vtysh`, then `config save -y`.

Check from spine1: `vtysh -c 'show bgp summary'`. The session to leaf1 should
reach `Established` within a few seconds and show prefixes received. The one to
leaf2 stays down until you configure leaf2.

Then, still on spine1:

```
vtysh -c 'show ip route 10.10.1.0/24'
```

5. Where did spine1 learn gpu1's subnet, and what's the next hop?

### Part 4: spine2 and leaf2

Configure spine2 and leaf2 the same way. Then, from the codespace terminal
(not inside a switch):

```
make check
```

Every line should say PASS, including the last one: leaf1 has two
equal-cost paths to gpu3's subnet, one through each spine.

If a check fails, work from the bottom up, as the
[SONiC cheatsheet](../../docs/SONIC-CHEATSHEET.md#troubleshooting) shows:
port up, address right, neighbor address and AS right, prefix announced.
`show interfaces status`, `show ip interfaces` and `vtysh -c 'show bgp summary'`
find almost every mistake in this lab.

If you're stuck, the files in `fabric/configs/` are the answer key: they're
what `make up` runs. Try for a while before you open them.

### Start over

`make reset-blank` wipes all four switches back to empty. `make reset` builds
the finished fabric from the answer key.

## Check yourself

1. Why does each spine–leaf link use a /31 and not a /24?
2. Why did leaf1's BGP sessions stay down after you configured leaf1, even
   though leaf1's configuration was correct?
3. What would `make check` show if leaf1 had `maximum-paths 1` instead of 8,
   and what would gpu1's traffic to gpu3 lose?
4. You ran `write memory` but forgot `config save -y` on a switch. What would
   that switch lose if it rebooted?

Answers:

1. A point-to-point link only ever has two ends, and a /31 holds exactly two
   addresses (RFC 3021), so a fabric with thousands of links doesn't waste
   address space on them.
2. BGP needs both ends. Until spine1 had its address, its port up and its own
   neighbor statement for leaf1, nothing answered leaf1's connection attempts.
3. The ECMP check would fail: leaf1 would install one path to 10.10.3.0/24
   instead of two. All of gpu1's traffic to gpu3 would use one spine, so half
   of leaf1's uplink bandwidth would sit idle for that traffic.
4. Its addresses and port states. FRR would still have the BGP configuration,
   but with no addresses and the ports down the sessions couldn't come up.
