# Lab 6: Build the underlay and turn on ECMP

**Time:** about 2.5 hours. **Needs:** your lab codespace, your AI calculator kit or the [by-hand worksheet](../../m00-start-here/lab/by-hand-worksheet.md), and your address and ASN plan from Lab 5, part 7.

This lab wraps two labs from the fabric: [Lab 6A, Build the fabric yourself](../../../../labs/01-build-the-fabric/README.md) and part 1 of [Lab 6B, ECMP](../../../../labs/04-ecmp/README.md). Follow their steps on the switches; this page adds the questions for this module and the answer key.

## What

You'll take four empty SONiC switches to a working eBGP fabric from the plan you wrote in module 5, prove it from three directions, turn ECMP off and on, and find a broken session from the bottom up.

## Why

This is the fabric every later lab runs on. Part 3 of the course troubleshoots it, so building it once by hand is how you'll know what normal looks like.

## How

### Part 1: Look at a finished underlay

Start with the fabric as it ships:

<!-- on: codespace shell -->
```
make up
make check
docker exec clab-fabric-leaf1 vtysh -c 'show bgp summary'
docker exec clab-fabric-leaf1 vtysh -c 'show ip bgp 10.10.3.0/24'
```

1. How many BGP sessions does leaf1 have, and in which AS are its neighbors?
2. What's the AS path on each path to 10.10.3.0/24? Why does it never contain 65101?
3. With the kit: how many BGP sessions does a fabric of 128 leaves and 64 spines run? How many does each leaf run?

### Part 2: Compare your plan, then build leaf1

Open Lab 6A and compare its plan table with the one you wrote in Lab 5, part 7. They should match.

4. Write down any difference between your plan and Lab 6A's. Which one would `make check` accept?

Then do Lab 6A parts 1 and 2 (`make blank`, then leaf1 step by step). Answer Lab 6A's own questions as you go, and these:

5. After leaf1 is done and nothing else is, what state are its two neighbors in? Why isn't that an error?
6. Which of the commands you typed went into SONiC's config database, and which into FRR?

### Part 3: Finish and prove the fabric

Do Lab 6A parts 3 and 4: spine1, then spine2 and leaf2, until `make check` passes. Then prove it three ways:

<!-- on: codespace shell -->
```
make check
make pingmesh
docker exec clab-fabric-gpu1 traceroute -n 10.10.3.11
```

7. How many switch hops does gpu1 to gpu3 take, and which switches are they? Does that match what module 5 said a two-tier fabric always takes between leaves?
8. Run the traceroute three or four more times. Does the spine change? Why or why not?

You built this fabric by hand, and a codespace stop loses it. Before you take a break, save it:

<!-- on: codespace shell -->
```
make save
```

When you come back, `make restore` rebuilds the fabric with your configuration, and `make check` should pass again within a minute.

### Part 4: ECMP on and off

Do Lab 6B part 1 (see the paths, set `maximum-paths 1`, put it back to 8). Then:

9. With `maximum-paths 1`, what fraction of leaf1's uplink bandwidth can traffic to leaf2 use?
10. Both of leaf1's paths read 65100 65102. If spine2 were in AS 65200 instead, what would the second path read, and what would FRR need before it treated the two as equal?

### Part 5: Find a broken session

Break the fabric with a ticket from the capstone. It says only what users noticed:

<!-- on: codespace shell -->
```
make break TICKET=1
```

11. Work from the bottom up (port, address, neighbor address and AS, prefix). Which check found it, and on which switch?
12. Fix it on the switch, then run `make grade`. Write the one-line cause you'd put in the ticket.

If you're stuck: `vtysh -c 'show bgp summary'` on both ends of each leaf's links, and compare each `neighbor` line with the plan.

## Answer key

1. Two, both in AS 65100 (spine1 and spine2).
2. 65100 65102: the spines' AS, then leaf2's. leaf1 never sees its own AS because the route started at leaf2 and went up one spine and straight down. If it had, leaf1 would drop it.
3. 8,192 sessions in all, one per leaf-to-spine link. Each leaf runs 64, one per spine.
4. They should match. If yours differs, `make check` accepts Lab 6A's, because the checks test those addresses and ASes. Note your difference; it isn't wrong, just not what this fabric expects.
5. `Active` (or `Connect`): leaf1 is trying to open the sessions and nothing answers, because the spines have no addresses or BGP yet. A session needs both ends.
6. Config database: `config loopback add`, `config interface ip add`, `config interface startup`, saved with `config save -y`. FRR: everything in `vtysh` from `router bgp` to `write memory`.
7. Three switch hops: leaf1, a spine, leaf2, then gpu3. Yes: any leaf to any other leaf in two tiers crosses exactly one spine.
8. It stays the same. Each traceroute probe is a new flow, but this fabric hashes on addresses only by default (module 9), so every probe from gpu1 to gpu3 takes the same spine. A different pair may take the other spine.
9. Half: one uplink of two.
10. 65200 65102. The two paths have the same length but go through different ASes, so FRR needs `bgp bestpath as-path multipath-relax` before it installs both. With a shared spine AS you don't need it.
11. The neighbor check. On leaf2, `show bgp summary` shows the session to spine1 (10.0.1.2) down; its `neighbor 10.0.1.2 remote-as` says 65199, and the plan says 65100.
12. In `vtysh` on leaf2: `configure terminal`, `router bgp 65102`, `neighbor 10.0.1.2 remote-as 65100`, `end`, `write memory`. Cause: "leaf2's session to spine1 had the wrong remote AS (65199), so traffic between the racks used only spine2."
