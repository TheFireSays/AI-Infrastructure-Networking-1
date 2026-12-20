# Labs for AI Infrastructure Networking: The Fabric Behind GPU Clusters

Hands-on labs for the course *AI Infrastructure Networking: The Fabric Behind GPU Clusters*. Everything runs in your web
browser. You don't install anything, and you don't need to know a programming
language. The labs are about networking.

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/TheFireSays/AI-Infrastructure-Networking-1?quickstart=1)

## What you need

- A free GitHub account.
- A web browser. Chrome, Edge or Firefox all work.

## Start the lab

1. Select **Open in GitHub Codespaces** above, then **Create codespace**.
2. Wait for the setup to finish. The first start takes a few minutes because it
   downloads the SONiC switch image. Later starts are faster.
3. In the terminal at the bottom of the screen, type:

   ```
   make up
   ```

4. Wait about a minute, then check the fabric:

   ```
   make check
   ```

   Every line should say PASS.

You now have a small AI fabric running: two spine switches, two leaf switches
and four GPU hosts. The switches run SONiC, the open source network operating
system that many hyperscalers use.

```
       spine1          spine2
         |   \        /   |
         |     \    /     |
         |     /    \     |
       leaf1            leaf2
       /   \            /   \
    gpu1   gpu2      gpu3   gpu4
```

## Get onto a switch

```
docker exec -it clab-fabric-leaf1 bash
```

You are now on leaf1. Try `show interfaces status`. To leave the switch, type `exit`.

For a GPU host, use `docker exec -it clab-fabric-gpu1 bash`.

The [SONiC cheatsheet](docs/SONIC-CHEATSHEET.md) lists the commands you'll use most.

## Everyday commands

| Command | What it does |
| --- | --- |
| `make up` | Builds the fabric from the config files |
| `make blank` | Builds the fabric with empty switches, for you to configure (Lab 6A) |
| `make check` | Checks BGP and pings between the GPU hosts |
| `make pingmesh` | Pings every GPU host from every other one and shows the result as a table |
| `make down` | Removes the fabric |
| `make reset` | Removes the fabric and builds it again, the fix for most problems |
| `make reset-blank` | Removes the fabric and builds it again with empty switches |
| `make save` | Saves every switch's configuration to `saved/`, before you stop the codespace |
| `make restore` | Rebuilds the fabric from `saved/`, with your `make links` settings, hash setting, VXLAN MTU and host addresses: the fabric doesn't survive a codespace stop |

## Traffic and troubleshooting commands

Course 1's labs use these to slow links down, send GPU-style traffic and read what happened.

| Command | What it does |
| --- | --- |
| `make links SPEED=200M` | Sets every link's speed. Add `DELAY=20ms`, `LOSS=1` (percent) or `QUEUE=100` with `LINK=leaf2-gpu3` to change one link |
| `make traffic PATTERN=ring SIZE=50M` | Sends a traffic pattern between the GPU hosts and prints a flow log. Patterns: `ring`, `alltoall`, `pipeline`, `incast`, `split`, and `pair` with `FROM=` and `TO=` |
| `make allreduce SIZE=200M` | Runs a ring all-reduce across the four GPU hosts and prints its time |
| `make counters` | Shows every switch port's counters in one table; `make counters-clear` zeroes them |
| `make break` | Breaks something on the fabric and gives you a trouble ticket |
| `make grade` | Checks the fabric is healthy; `STRICT=1` for the capstone |

## Your free hours

A free GitHub account includes 120 core hours of Codespaces a month. The lab
uses a 2-core machine, so that's 60 hours of lab time a month.

- The codespace stops by itself after 30 minutes without activity.
- Stop it yourself when you finish: on github.com/codespaces, open the menu
  next to your codespace and choose **Stop codespace**.
- A stopped codespace keeps your files and uses no compute hours (its disk still
  counts toward the free 15 GB of storage). GitHub deletes a
  codespace after 30 days without use, so save configs you care about by
  committing them to your fork.
- GitHub won't charge you unless you add a payment method and a spending limit
  yourself. With the default settings, the codespace just stops when the hours run out.

## If something goes wrong

1. Run `make reset`, then `make check` again.
2. Still failing? Stop the codespace and start it again from github.com/codespaces.
3. Last resort: delete the codespace and create a new one. Copy any notes you
   want to keep first.

## Labs

| Lab | Topic |
| --- | --- |
| [00 First fabric](labs/00-first-fabric/README.md) | Start the fabric, look around and break things on purpose |
| [01 Build the fabric (Course 1 Lab 6A)](labs/01-build-the-fabric/README.md) | Start with empty switches and configure addresses, ports and BGP yourself |
| [02 MTU (Course 1 Lab 7A)](labs/02-mtu/README.md) | Measure the path MTU, watch path MTU discovery work, and find a mismatched link that BGP doesn't notice |
| [03 BFD (Course 1 Lab 7B)](labs/03-bfd/README.md) | Break a link the quiet way, see BGP miss it for three minutes, then turn on BFD and watch the fabric route around it in about a second |
| [04 ECMP (Course 1 Lab 6B)](labs/04-ecmp/README.md) | Send many flows between two GPUs, watch them all pile onto one uplink, then change the hash and add source-port entropy until both uplinks carry traffic |
| [05 QoS](labs/05-qos/README.md) | Build a lossless class for RoCE: DSCP classification, PFC on one priority, ECN thresholds and the PFC watchdog, checked all the way down to the ASIC database |
| [06 VXLAN EVPN (Course 1 Lab 8A)](labs/06-vxlan-evpn/README.md) | Stretch one Layer 2 network across the routed fabric with VXLAN and EVPN, read the encapsulation on the wire, and find where jumbo frames stop when the underlay leaves no room for the 50-byte header |
| [07 Load balancing (Course 1 Lab 9A)](labs/07-load-balancing/README.md) | Run job-shaped traffic across the fabric, read every port's counters in one table, and measure how the hash spreads flows, what oversubscribed uplinks cost and how ring order changes what crosses the spines |
| [08 Incast (Course 1 Lab 10A)](labs/08-incast/README.md) | Send three hosts to one at once, find the port where the drops land, shrink the queue until it overflows, and work out how much buffer would have held the burst |
| [09 Gray link (Course 1 Lab 11A)](labs/09-gray-link/README.md) | Find a link that loses a few packets in a hundred while every check passes, from the edge, by path and in the counters, then drain it, repair it and return it to service |
| [10 Capstone (Course 1 Lab 12A)](labs/10-capstone/README.md) | Build the fabric from blank switches, sign it off with `make grade`, work five trouble tickets, and write a short design note |

More labs are added as the course grows.

## License

The code in this repository (Makefile, scripts, fabric configuration, tests and
tools) is under the [MIT license](LICENSE). The lab guides and other written
material are under [CC BY-NC-SA 4.0](LICENSE-guides.md): you can use, share and
adapt them with credit, but not sell them. The SONiC image and the other software
the labs download come under their own licenses.
