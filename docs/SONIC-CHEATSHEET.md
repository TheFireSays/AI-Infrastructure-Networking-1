# SONiC command cheatsheet

Every command here was run on `leaf1` in this lab's fabric by the `lab-check`
workflow (SONiC branch 202511, FRR 10.4). Sample output is trimmed from those
runs. The full results are on the repo's `ci-results` branch.

## Getting onto a switch

```bash
docker exec -it clab-fabric-leaf1 bash
```

Or right-click a switch in the containerlab panel and choose **Attach shell**.
You're root on the lab switch, so no command needs `sudo`.

SONiC gives you two command lines on the same box:

| Tool | Used for | Example |
| --- | --- | --- |
| SONiC CLI (`show`, `config`, `sonic-clear`) | Ports, addresses, counters, QoS, saving | `show interfaces status` |
| FRR (`vtysh`) | Routing: BGP, routes, route maps | `vtysh -c 'show bgp summary'` |

Type `vtysh` alone to get an interactive routing prompt (`leaf1#`), the same
style as most network operating systems. `exit` leaves it.

Every `show` command takes `-h` for help, for example `show interfaces -h`.

---

## 1. Identity and health

| Command | What it tells you |
| --- | --- |
| `show version` | SONiC build, Debian version, kernel, platform, HwSKU, uptime |
| `show platform summary` | Platform, HwSKU, ASIC type (`vs` means virtual) |
| `show uptime` | How long the switch has been up |
| `show system-memory` | Memory use |
| `show feature status` | Which SONiC features are on (bgp, lldp, teamd ...) |
| `show services` | The processes behind each service |
| `supervisorctl status` | Each SONiC daemon and whether it's running (lab view) |
| `show logging \| tail -30` | The newest syslog lines |
| `show logging bgpd \| tail -20` | Log lines from one process |

```
$ show platform summary
Platform: x86_64-kvm_x86_64-r0
HwSKU: Force10-S6000
ASIC: vs
ASIC Count: 1
```

```
$ supervisorctl status          (trimmed)
bgpd          RUNNING   pid 539, uptime 0:00:51
orchagent     RUNNING   pid 183, uptime 0:01:04
portsyncd     RUNNING   pid 180, uptime 0:01:05
redis-server  RUNNING   pid 119, uptime 0:01:08
```

`supervisorctl status` returns exit code 3 when any program is stopped. Some
are stopped on purpose on the virtual switch, so that's normal.

## 2. Interfaces

| Command | What it tells you |
| --- | --- |
| `show interfaces status` | Every port: lanes, speed, MTU, oper and admin state |
| `show interfaces status Ethernet0` | One port |
| `show interfaces description` | Port descriptions |
| `show ip interfaces` | Layer 3 ports with their IPv4 addresses and state |
| `show ipv6 interfaces` | The same for IPv6 |
| `ip -br addr` | Linux view of every address, one line per port |
| `show arp` | Neighbors' MAC addresses learned on each port |
| `show interfaces transceiver presence` | Optics (all "Not present" on the virtual switch) |

```
$ show interfaces status          (trimmed)
  Interface        Lanes    Speed    MTU    Alias         Vlan    Oper    Admin
  Ethernet0  25,26,27,28      10G   9100    fortyGigE0/0  routed  up      up
  Ethernet4  29,30,31,32      10G   9100    fortyGigE0/4  routed  up      up
 Ethernet16  45,46,47,48     100G   9100    fortyGigE0/16 routed  down    down
```

- **Admin** is what you configured (`startup` or `shutdown`).
  **Oper** is whether the link actually works.
- Admin up and oper down means a cabling or far-end problem.
- On the virtual switch, cabled ports report 10G. That's an artifact of the
  virtual ports, not your config.

```
$ show ip interfaces
Interface    IPv4 address/mask    Admin/Oper
Ethernet0    10.0.1.1/31          up/up
Ethernet4    10.0.2.1/31          up/up
Ethernet8    10.10.1.1/24         up/up
Ethernet12   10.10.2.1/24         up/up
Loopback0    10.255.0.11/32       up/up
```

### Lab wiring rule

In `fabric/fabric.clab.yml`, `eth1` is the wire behind `Ethernet0`, `eth2`
behind `Ethernet4`, `eth3` behind `Ethernet8`, and so on (port number is
4 times one less than the eth number).

## 3. Configuring ports and addresses

| Command | Does |
| --- | --- |
| `config interface startup Ethernet16` | Admin up (SONiC ports start admin down) |
| `config interface shutdown Ethernet16` | Admin down |
| `config interface ip add Ethernet16 192.168.99.1/24` | Add an address |
| `config interface ip remove Ethernet16 192.168.99.1/24` | Remove an address |
| `config interface mtu Ethernet16 9100` | Set the MTU |
| `config loopback add Loopback0` | Create a loopback |
| `config save -y` | Save to `/etc/sonic/config_db.json` |

`config` changes take effect at once. `config save -y` only matters if the
switch reloads. In this lab, `make reset` rebuilds every switch from the
files in `fabric/configs/`, so put changes you want to keep there.

## 4. BGP

The SONiC CLI wraps FRR, so both of these work. On real switches you'll see
both styles.

| SONiC CLI | FRR (`vtysh -c '...'`) | Shows |
| --- | --- | --- |
| `show ip bgp summary` | `show bgp summary` | Each neighbor, its state and prefixes received |
| `show ip bgp neighbors` | `show bgp neighbors 10.0.1.0` | Full detail on a session, including the last error |
| `show ip bgp network 10.10.3.0/24` | `show bgp ipv4 unicast 10.10.3.0/24` | Every path to one prefix |
| `show runningconfiguration bgp` | `show running-config` | The BGP config |
| | `show bgp ipv4 unicast` | The whole BGP table |
| | `show bgp ipv4 unicast neighbors 10.0.1.0 advertised-routes` | What you send a neighbor |
| | `show bgp ipv4 unicast neighbors 10.0.1.0 routes` | What you accepted from a neighbor |

```
$ vtysh -c 'show bgp summary'          (trimmed)
BGP router identifier 10.255.0.11, local AS number 65101
Neighbor   V    AS   MsgRcvd MsgSent  Up/Down  State/PfxRcd  PfxSnt  Desc
10.0.1.0   4  65100        6       6  00:00:19            4       8  spine1
10.0.2.0   4  65100        6       7  00:00:22            4       8  spine2
```

- A number under **State/PfxRcd** means the session is up (Established) and
  that many prefixes came in.
- A word there (`Active`, `Idle`, `Connect`) means the session is down.

```
$ vtysh -c 'show bgp ipv4 unicast'          (trimmed)
     Network          Next Hop        Path
 *>  10.10.3.0/24     10.0.2.0        65100 65102 i
 *=                   10.0.1.0        65100 65102 i
```

`*>` is the best path and `*=` is an equal-cost path also in use (ECMP).

### Configuring BGP in vtysh

```
vtysh
configure terminal
router bgp 65101
 neighbor 10.0.1.0 remote-as 65100
 address-family ipv4 unicast
  network 10.10.1.0/24
  maximum-paths 8
 exit-address-family
end
write memory
```

`maximum-paths 8` lets BGP install up to 8 equal-cost paths. Without it you
get one path and no ECMP. `write memory` saves the routing config.

The SONiC-style `show ip bgp neighbors 10.0.1.0 advertised-routes` doesn't
work in this lab, because it looks for neighbors in SONiC's config database
and the lab sets BGP up in vtysh. Use the vtysh form above.

## 5. Routes, from software down to the chip

A route passes through several layers. Checking each one tells you where it
got stuck.

| Layer | Command |
| --- | --- |
| Routing table (FRR) | `show ip route` or `vtysh -c 'show ip route'` |
| One prefix | `show ip route 10.10.3.0/24` |
| Linux kernel | `ip route show` |
| Path for one address | `ip route get 10.10.3.11` |
| Sent to SONiC (APPL_DB) | `sonic-db-cli APPL_DB keys 'ROUTE_TABLE:10.10.*'` |
| Sent to the chip (ASIC_DB) | `sonic-db-cli ASIC_DB keys '*ROUTE_ENTRY*' \| grep 10.10.3` |

```
$ show ip route 10.10.3.0/24
Routing entry for 10.10.3.0/24
  Known via "bgp", distance 20, metric 0, best
  * 10.0.1.0, via Ethernet0
  * 10.0.2.0, via Ethernet4
```

Two lines starting with `*` means two next hops are installed: ECMP across
both spines. Route codes: `B` BGP, `C` connected, `K` kernel, `>` selected,
`*` installed. A next hop marked `q` instead of `*` is queued: FRR has
handed it to SONiC and is waiting for SONiC to confirm. On SONiC-VS that
confirmation sometimes lags or never comes, while traffic already flows, so
treat `q` like `*` here and check with a ping.

## 6. SONiC's databases

SONiC keeps its state in Redis databases. Reading them shows what each layer
of the switch believes.

| Database | Holds | Example |
| --- | --- | --- |
| CONFIG_DB | What you configured | `sonic-db-cli CONFIG_DB keys 'INTERFACE\|*'` |
| APPL_DB | What services want programmed | `sonic-db-cli APPL_DB hgetall 'PORT_TABLE:Ethernet0'` |
| ASIC_DB | What was sent to the chip | `sonic-db-cli ASIC_DB keys '*ROUTE_ENTRY*'` |
| STATE_DB | What actually happened | `sonic-db-cli STATE_DB hgetall 'PORT_TABLE\|Ethernet0'` |
| COUNTERS_DB | Counters | read through `show ... counters` |

Note the separators: CONFIG_DB and STATE_DB keys use `|`, APPL_DB uses `:`.

`show runningconfiguration all` prints all of CONFIG_DB as JSON.
`show runningconfiguration interfaces` and `show runningconfiguration ports
Ethernet0` print parts of it.

## 7. Counters

| Command | Shows |
| --- | --- |
| `sonic-clear counters` | Zeroes the port counters |
| `show interfaces counters` | Packets in and out, errors and drops per port |
| `show interfaces counters errors` | Only the error and drop columns |
| `show interfaces counters rif` | Per routed-interface counters |
| `show queue counters Ethernet0` | Per-queue packets and drops |
| `counterpoll show` | Which counters are being collected, and how often |
| `portstat` | The same as `show interfaces counters` |

```
$ show interfaces counters          (after a 50-packet ping from gpu1 to gpu3)
      IFACE  STATE  RX_OK  RX_ERR  RX_DRP  TX_OK  TX_ERR  TX_DRP
  Ethernet0      U      0       0       0     50       0       0
  Ethernet4      U     50       0       0      1       0       0
  Ethernet8      U     50       0       0     50       0       0
```

Read it like this: the pings came in from gpu1 on Ethernet8 and left toward
spine1 on Ethernet0. The replies came back from spine2 on Ethernet4. ECMP
hashes each direction on its own, so the two directions can take different
spines.

The rate columns (`RX_BPS`, `TX_UTIL`) show N/A on the virtual switch.

## 8. QoS, PFC, ECN and buffers

These show the lossless setup that RoCE fabrics depend on. The virtual switch
accepts and displays the config, but there's no real chip behind it, so the
counters don't react to real congestion. Use the course simulators for that.

| Command | Shows |
| --- | --- |
| `show ecn` | The WRED and ECN profile (thresholds and marking probability) |
| `show mmu` | Buffer pools and profiles |
| `show pfc counters` | PFC pause frames sent and received per priority |
| `show pfc asymmetric` | Whether PFC is asymmetric per port |
| `show priority-group watermark headroom` | Peak headroom use per priority group |
| `show queue counters Ethernet0` | Per-queue traffic and drops |
| `show buffer information` | Buffer pools and profiles in use |

To change these settings (each command writes CONFIG_DB):

| Command | Does |
| --- | --- |
| `config qos reload --no-dynamic-buffer` | Loads SONiC's default QoS: DSCP maps, PFC on priorities 3 and 4, WRED on the lossless queues |
| `show pfc priority` | Which priorities have PFC on, per port |
| `config interface pfc priority Ethernet0 3 on` | Turns PFC on (or `off`) for one priority on one port |
| `config ecn -profile AZURE_LOSSLESS -gmin 153600 -gmax 600000 -gdrop 5` | Sets a WRED/ECN profile's green thresholds (bytes) and marking probability (%) |
| `config pfcwd start --action drop Ethernet0 200 --restoration-time 200` | Starts the PFC watchdog on a port: 200 ms to detect a stuck queue, drop its traffic, 200 ms to restore |
| `show pfcwd config` | Which ports have the watchdog, with its action and timers |
| `config pfcwd stop` | Stops the watchdog on every port |

```
$ show ecn          (trimmed)
Profile: AZURE_LOSSLESS
ecn                      ecn_all
green_min_threshold      1048576
green_max_threshold      2097152
green_drop_probability   5
```

ECN marking starts when a queue passes the min threshold (1 MB here). The
marking chance rises to the profile's 5% at the max threshold (2 MB), and
above the max every ECN-capable packet is marked.

## 9. Saving and recovering

| Command | Does |
| --- | --- |
| `config save -y` | Saves port and address config |
| `vtysh -c 'write memory'` | Saves routing config |
| `supervisorctl stop bgpd` / `start bgpd` | Stops or starts one daemon (lab view) |
| `vtysh -b` | Reloads the saved routing config into running daemons |
| `make reset` (outside the switches) | Rebuilds the whole fabric from `fabric/configs/` |

After a `supervisorctl start bgpd`, BGP comes back with an empty config
(`% BGP instance not found`). Run `vtysh -b` to load the saved config.

## 10. Troubleshooting

### Work from the bottom up

| Step | Question | Command |
| --- | --- | --- |
| 1 | Is the port up? | `show interfaces status Ethernet0` |
| 2 | Is the address right? | `show ip interfaces` |
| 3 | Can I reach the neighbor? | `ping -c 2 10.0.1.0` |
| 4 | Is BGP up? | `show ip bgp summary` |
| 5 | Is the route there? | `show ip route 10.10.3.0/24` |
| 6 | Did it reach the chip? | `sonic-db-cli APPL_DB keys 'ROUTE_TABLE:10.10.3*'` |
| 7 | Is every service running? | `supervisorctl status` |
| 8 | What do the logs say? | `show logging \| tail -30` |

### What each problem looks like

These are from the lab's own break-and-fix test.

| Problem | What you see | Fix |
| --- | --- | --- |
| Port shut | `show interfaces status`: Admin down. BGP to that spine shows `Active`. The route keeps one next hop, marked `inactive` for the dead one. | `config interface startup Ethernet0` |
| Wrong neighbor AS | BGP shows `Idle`. `vtysh -c 'show bgp neighbors 10.0.1.0'` says `Notification sent (OPEN Message Error/Bad Peer AS)`. | Set the right `remote-as` |
| Wrong address on a link | `ping` to the neighbor fails. BGP can stay up for up to 3 minutes until its hold timer runs out, so don't trust BGP alone. | Put the right address back |
| bgpd stopped | `vtysh` says `bgpd is not running`. `supervisorctl status bgpd` says STOPPED. | `supervisorctl start bgpd`, then `vtysh -b` |

### Packet tools

| Where | Command | Use |
| --- | --- | --- |
| Switch | `ping -c 2 10.0.1.0` | Reach a neighbor |
| Switch | `tcpdump -ni Ethernet0 -c 20` | Watch packets on a port |
| Switch | `ethtool Ethernet0` | Port details |
| GPU host | `traceroute -n 10.10.3.11` | Hop-by-hop path |
| GPU host | `mtr -n 10.10.3.11` | Continuous path and loss |
| GPU host | `iperf3 -s` on one, `iperf3 -c <ip> -P 4` on another | Traffic between hosts |

Get onto a GPU host with `docker exec -it clab-fabric-gpu1 sh`. In the test,
`iperf3 -P 4` between gpu1 and gpu3 moved about 750 Mbit/s. The switches
forward in software here, so use iperf3 to see where traffic goes, not how
fast a real fabric is.

`traceroute` isn't installed on the switches. Run it from a GPU host.

## 11. What doesn't work on the lab switch

| Command | Why | Use instead |
| --- | --- | --- |
| `show lldp table`, `show lldp neighbors` | The LLDP daemon isn't in the virtual switch image | The topology file, or `show arp` |
| `show ip bgp neighbors <ip> advertised-routes` | Looks for neighbors in CONFIG_DB, and the lab configures BGP in vtysh | `vtysh -c 'show bgp ipv4 unicast neighbors <ip> advertised-routes'` |
| `show qos interface`, `show interfaces pfc asymmetric` | Not commands in this SONiC release | `show pfc asymmetric`, `show ecn`, `show mmu` |
| `config interface description` | Not a command in this SONiC release | Leave descriptions out, or read the topology file |
| Counter rate columns | No real chip | Packet counts still work |

### Lab helpers

On a real switch, SONiC's services each run in their own container and the
CLI reaches them with `sudo docker exec`. The lab switch is one container, so
`fabric/configs/lab-shims.sh` adds two small stand-ins for `sudo` and
`docker`. That's what lets `show ip bgp summary`, `show ip route` and
`sonic-clear counters` work here. You won't notice them, but if you see
`/usr/local/bin/docker` in an error message, that's where it came from.
