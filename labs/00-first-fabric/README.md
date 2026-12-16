# Lab 00: Your first fabric

**Time:** about 45 minutes

## What

You'll start a small leaf-spine fabric, look at it the way an operator would,
then break it on purpose and use show commands to find what broke.

## Why

Every later lab builds on this fabric. If you can read its state with a few
commands, you can spend the rest of the course on the networking ideas instead
of fighting the tools.

## How

### Part 1: Start it

In the codespace terminal:

```
make up
make check
```

Every line of `make check` should say PASS.

### Part 2: Look around

Get onto leaf1:

```
docker exec -it clab-fabric-leaf1 bash
```

Run each command and answer the question under it. The
[SONiC cheatsheet](../../docs/SONIC-CHEATSHEET.md) explains each one.

1. `show interfaces status`
   Which ports are up? Which neighbor is behind each port?
   (Hint: the comments at the top of `fabric/configs/leaf1.sh` list the wiring.)
2. `vtysh -c 'show bgp summary'`
   How many BGP neighbors does leaf1 have, and how many prefixes came from each?
3. `vtysh -c 'show ip route 10.10.3.0/24'`
   How many next hops does leaf1 have for gpu3's subnet? Why that number?
4. `show interfaces counters`
   Note the RX_OK and TX_OK numbers on Ethernet0 and Ethernet4.

Leave the switch with `exit`. Send traffic from gpu1 to gpu3:

```
docker exec clab-fabric-gpu1 ping -c 100 -i 0.05 10.10.3.11
```

5. Go back onto leaf1 and run `show interfaces counters` again.
   Which uplink carried the pings? Did both uplinks carry some?
   (One ping flow always hashes to one path. A later lab comes back to this.)

### Part 3: Break it and find the break

Make each break on leaf1, then use show commands to find the symptom.
Fix it before moving to the next break.

| Break | Command to break it | Command to fix it |
| --- | --- | --- |
| Shut an uplink | `config interface shutdown Ethernet0` | `config interface startup Ethernet0` |
| Wrong neighbor AS | `vtysh -c 'conf t' -c 'router bgp 65101' -c 'neighbor 10.0.1.0 remote-as 65199'` | Same command with `65100` |
| Stop BGP | `supervisorctl stop bgpd` | `supervisorctl start bgpd` |

For each break, write down:

- Which command showed you the problem first?
- What did it say?
- Did traffic from gpu1 to gpu3 still work? Why or why not?

### Part 4: Reset

```
make reset
make check
```

`make reset` rebuilds every switch from its config file, so it undoes anything
you changed.

## Check yourself

- Why does leaf1 have two next hops to gpu3's subnet, but only one to gpu2's?
- When you shut Ethernet0, why did gpu1 still reach gpu3?
- What would happen to gpu1's traffic if both uplinks went down?
