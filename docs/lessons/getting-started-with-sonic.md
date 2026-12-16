# Lesson: Getting started with SONiC

Recording plan for three short videos. Concept videos stay near 6 minutes,
and demo videos are split into chapters so students can jump around.

| Video | Type | Target length |
| --- | --- | --- |
| 1. What SONiC is and why it matters | Concept, slides and diagram | 6 min |
| 2. Configure and show | Demo in the lab, chaptered | 12 min |
| 3. Troubleshoot and diagnose | Demo in the lab, chaptered | 10 min |

Before recording videos 2 and 3: open a fresh codespace, run `make up` and
`make check`, and make the terminal font large (Ctrl and + in the browser).

---

## Video 1: What SONiC is and why it matters

### What

SONiC (Software for Open Networking in the Cloud) is an open source network
operating system for data center switches. It's Debian Linux plus a set of
services that each do one job, with a database in the middle.

### Why

- Microsoft built it to run Azure's switches and open sourced it in 2016.
  It's now a Linux Foundation project.
- The same SONiC can run on switches with different chips because it talks to
  the chip through SAI, the Switch Abstraction Interface. Operators pick
  hardware without relearning the operating system.
- It's Linux, so standard tools and automation work on the switch itself.
- Many large AI and cloud fabrics run SONiC or a vendor build of it, so it's
  worth knowing for back-end GPU fabrics.

### How it works (diagram for the slide)

```
  config / vtysh        (you)
        |
     CONFIG_DB          what you asked for
        |
  managers (portmgrd, intfmgrd, bgpcfgd ...)
        |
     APPL_DB            what the services want programmed
        |
    orchagent  (swss)
        |
     ASIC_DB            what the chip should hold
        |
      syncd  --> SAI --> switch chip
        |
  STATE_DB, COUNTERS_DB  what actually happened
```

Talking points:

- Every service reads from and writes to Redis databases. To see what the
  switch is doing, you can read the databases directly.
- Routing runs in FRR, the same open source routing suite many Linux routers
  use. `vtysh` is FRR's command line.
- The `config` command changes the switch. The `show` command reads it.
- In our lab, the switch chip is simulated. Control plane and config behave
  as on hardware, but there's no real buffer or line-rate behavior.

### Questions

1. Which layer lets the same SONiC run on chips from different vendors?
2. If `show` says a route exists but traffic doesn't flow, which database
   would you check to see what was sent to the chip?

---

## Video 2: Configure and show

All commands run on leaf1: `docker exec -it clab-fabric-leaf1 bash`.
On this image you're already root, so there's no `sudo`.

### Chapter 1: Get onto the switch (1 min)

- Show the topology diagram from the README.
- `docker exec -it clab-fabric-leaf1 bash`
- `show version`: the SONiC build, Debian version, platform and HwSKU.
  `ASIC: vs` means the chip is virtual.

### Chapter 2: Ports and addresses (3 min)

- `show interfaces status`: explain Lanes, Speed, MTU, Oper and Admin.
- Point out the wiring rule: in the topology file eth1 is the wire behind
  Ethernet0, eth2 behind Ethernet4, and so on.
- `show ip interfaces`: each routed port with its address and Admin/Oper.
  leaf1 shows 10.0.1.1/31 and 10.0.2.1/31 to the spines, 10.10.1.1/24 and
  10.10.2.1/24 to the GPUs, and 10.255.0.11/32 on Loopback0.
- Point out that cabled ports report 10G. That's the virtual switch, not the config.
- Configure a port live, then show it:
  - `config interface ip add Ethernet16 192.168.99.1/24`
  - `config interface startup Ethernet16`
  - `show ip interfaces | grep Ethernet16` (the address is there)
  - `show interfaces status Ethernet16` (admin up, but oper stays down because nothing is cabled to it)
  - `config interface ip remove Ethernet16 192.168.99.1/24`

### Chapter 3: BGP (4 min)

- `show ip bgp summary`: two neighbors, 10.0.1.0 and 10.0.2.0, each with
  4 prefixes received. A number in that column means the session is up.
- `vtysh -c 'show bgp summary'`: the same from FRR, with the neighbor
  descriptions (spine1, spine2). Explain that SONiC's `show` wraps FRR, so
  students will meet both styles.
- `vtysh -c 'show bgp ipv4 unicast'`: the table. 10.10.3.0/24 has a `*>`
  path and a `*=` path: best plus an equal-cost path, both via AS 65100 65102.
- `show ip route 10.10.3.0/24`: two lines starting with `*` (or `q`, queued, which the cheatsheet explains), via Ethernet0
  and Ethernet4. That's ECMP across both spines.
- Optional, to show the layers: `sonic-db-cli APPL_DB keys 'ROUTE_TABLE:10.10.3*'`
  and `sonic-db-cli ASIC_DB keys '*ROUTE_ENTRY*' | grep 10.10.3` show the
  same route handed to SONiC and then to the chip.
- Open `fabric/configs/leaf1.sh` beside the terminal and walk through the BGP
  block line by line.

### Chapter 4: Saving and where config lives (2 min)

- `config save -y` writes `/etc/sonic/config_db.json`.
- `vtysh -c 'write memory'` saves the BGP config.
- In this lab, `make reset` rebuilds every switch from `fabric/configs/`.
  Changes you want to keep go in those files.

### Chapter 5: Counters (2 min)

- `sonic-clear counters`
- In a second terminal: `docker exec clab-fabric-gpu1 ping -c 50 -i 0.05 10.10.3.11`
- `show interfaces counters`: in the test run, 50 packets came in from gpu1
  on Ethernet8 and left on Ethernet0 toward spine1, and the 50 replies came
  back on Ethernet4 from spine2. ECMP hashes each direction on its own, so the
  two directions can use different spines. Your run may pick the other spine.
- `counterpoll show`: counters are collected every second for ports.

### Questions

1. Which command shows whether a port is admin down or oper down?
2. Why does leaf1 have two next hops to 10.10.3.0/24?
3. Where do you change a switch's config so it survives `make reset`?

---

## Video 3: Troubleshoot and diagnose

The method to teach: start at the bottom and move up. Is the port up? Does it
have the right address? Can I ping the neighbor? Is the BGP session up? Is
the route there? Did it reach the chip?

### Chapter 1: The checklist (1 min)

| Layer | Command |
| --- | --- |
| Port | `show interfaces status` |
| Address | `show ip interfaces` |
| Neighbor reachable | `ping -c 2 <neighbor ip>` |
| BGP session | `show ip bgp summary` |
| Route | `show ip route <prefix>` |
| Programmed | `sonic-db-cli APPL_DB keys 'ROUTE_TABLE:<prefix>'` |
| Services | `supervisorctl status` |
| Logs | `show logging \| tail -30` |

### Chapter 2: A port is shut (2 min)

- Break: `config interface shutdown Ethernet0`
- Find it: `show interfaces status Ethernet0` shows Oper down and Admin down.
  `vtysh -c 'show bgp summary'` shows spine1 as `Active` (a word instead of a
  prefix count means down).
  `vtysh -c 'show ip route 10.10.3.0/24'` lists 10.0.1.0 as `inactive` and
  keeps only the spine2 next hop.
- Point out that gpu1 still reaches gpu3 through spine2. That's why fabrics
  have more than one spine.
- Fix: `config interface startup Ethernet0`

### Chapter 3: Wrong neighbor AS (2 min)

- Break: `vtysh -c 'conf t' -c 'router bgp 65101' -c 'neighbor 10.0.1.0 remote-as 65199'`
- Find it: `vtysh -c 'show bgp summary'` shows spine1 as `Idle`.
  `vtysh -c 'show bgp neighbors 10.0.1.0'` shows
  `Notification sent (OPEN Message Error/Bad Peer AS)`: spine1 said it is
  AS 65100, which doesn't match what leaf1 expects.
- Fix: the same command with `65100`.

### Chapter 4: Wrong address on a link (2 min)

- Break: `config interface ip remove Ethernet4 10.0.2.1/31`, then
  `config interface ip add Ethernet4 10.0.2.5/31`
- Find it: `ip -br addr show Ethernet4` shows 10.0.2.5/31, which isn't in
  the same /31 as spine2's 10.0.2.0, and `ping -c 2 10.0.2.0` fails.
- Teaching point: in the test, `show bgp summary` still showed the spine2
  session up. BGP only notices when its hold timer runs out (up to 3 minutes
  with FRR's default timers). So a green BGP summary doesn't prove the link
  works. Check the layers below it.
- Fix: remove 10.0.2.5/31 and put back 10.0.2.1/31.

### Chapter 5: A process is down (2 min)

- Break: `supervisorctl stop bgpd`
- Find it: `vtysh -c 'show bgp summary'` complains that bgpd isn't running.
  `supervisorctl status` shows it stopped.
- Fix: `supervisorctl start bgpd`. Then `vtysh -c 'show bgp summary'` says
  `% BGP instance not found`: the restarted bgpd has no config.
- Run `vtysh -b` to load the saved routing config. Within about 20 seconds
  both sessions are back. This is why `write memory` matters.

### Chapter 6: When in doubt (1 min)

- `make reset` rebuilds the whole fabric from its config files.
- Show section 11 of the cheatsheet: the few commands that don't work on
  the virtual switch (LLDP, for one) and what to use instead, so students
  don't think they broke something.
- Show the GPU host tools: `traceroute -n 10.10.3.11` from gpu1 shows the
  path leaf1, a spine, leaf2, gpu3.

### Questions

1. A BGP session is down. Which two commands do you run first, and why in that order?
2. One uplink is down but traffic still flows. Which command proves the
   traffic moved to the other spine?
