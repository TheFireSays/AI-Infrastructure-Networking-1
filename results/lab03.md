# Lab 03 test

Every tagged command from the README, in order.

### 1. on codespace (shell, exit 0)

```
make pingmesh
```

```
from\to   gpu1   gpu2   gpu3   gpu4   
gpu1      -      ok     ok     ok     
gpu2      ok     -      ok     ok     
gpu3      ok     ok     -      ok     
gpu4      ok     ok     ok     -      
```

### 2. on codespace (shell, exit 0)

```
sudo containerlab tools netem set -n clab-fabric-leaf1 -i eth2 --loss 100
```

```
[1m╭[0m[1m───────────[0m[1m┬[0m[1m───────[0m[1m┬[0m[1m────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m────────────[0m[1m╮[0m
[1m│[0m[1m Interface [0m[1m│[0m[1m Delay [0m[1m│[0m[1m Jitter [0m[1m│[0m[1m Packet Loss [0m[1m│[0m[1m Rate (Kbit) [0m[1m│[0m[1m Corruption [0m[1m│[0m
[1m├[0m[1m───────────[0m[1m┼[0m[1m───────[0m[1m┼[0m[1m────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m────────────[0m[1m┤[0m
│ eth2      │ 0s    │ 0s     │ 100.00%     │ 0           │ 0.00%      │
╰───────────┴───────┴────────┴─────────────┴─────────────┴────────────╯
```

### 3. on codespace (shell, exit 0)

```
sudo containerlab tools netem set -n clab-fabric-spine2 -i eth1 --loss 100
```

```
[1m╭[0m[1m───────────[0m[1m┬[0m[1m───────[0m[1m┬[0m[1m────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m────────────[0m[1m╮[0m
[1m│[0m[1m Interface [0m[1m│[0m[1m Delay [0m[1m│[0m[1m Jitter [0m[1m│[0m[1m Packet Loss [0m[1m│[0m[1m Rate (Kbit) [0m[1m│[0m[1m Corruption [0m[1m│[0m
[1m├[0m[1m───────────[0m[1m┼[0m[1m───────[0m[1m┼[0m[1m────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m────────────[0m[1m┤[0m
│ eth1      │ 0s    │ 0s     │ 100.00%     │ 0           │ 0.00%      │
╰───────────┴───────┴────────┴─────────────┴─────────────┴────────────╯
```

### 4. on codespace (shell, exit 0)

```
make pingmesh
```

```
from\to   gpu1   gpu2   gpu3   gpu4   
gpu1      -      ok     lost   lost   
gpu2      ok     -      lost   lost   
gpu3      lost   lost   -      ok     
gpu4      lost   lost   ok     -      
```

### 5. on leaf1 (shell, exit 0)

```
show interfaces status Ethernet4
```

```
  Interface        Lanes    Speed    MTU    FEC         Alias    Vlan    Oper    Admin    Type    Asym PFC
-----------  -----------  -------  -----  -----  ------------  ------  ------  -------  ------  ----------
  Ethernet4  29,30,31,32      10G   9100    N/A  fortyGigE0/4  routed      up       up     N/A         N/A
```

### 6. on leaf1 (shell, exit 0)

```
vtysh -c 'show bgp summary'
```

```

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 11
RIB entries 15, using 1920 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65100         6         7       11    0    0 00:00:30            4        8 spine1
10.0.2.0        4      65100         6         7       11    0    0 00:00:57            4        8 spine2

Total number of neighbors 2
```

### 7. on leaf1 (shell, exit 0)

```
vtysh -c 'show ip route 10.10.3.0/24'
```

```
Routing entry for 10.10.3.0/24
  Known via "bgp", distance 20, metric 0, best
  Last update 00:00:29 ago
  q 10.0.1.0, via Ethernet0, weight 1
  q 10.0.2.0, via Ethernet4, weight 1
```

### 8. on leaf1 (shell, exit 0)

```
vtysh -c 'show bgp neighbors 10.0.2.0' | grep -i 'hold time'
```

```
  Hold time is 180 seconds, keepalive interval is 60 seconds
  Configured hold time is 180 seconds, keepalive interval is 60 seconds
```

### 9. on codespace (shell, exit 0)

```
sudo containerlab tools netem set -n clab-fabric-leaf1 -i eth2 --loss 0
```

```
[1m╭[0m[1m───────────[0m[1m┬[0m[1m───────[0m[1m┬[0m[1m────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m────────────[0m[1m╮[0m
[1m│[0m[1m Interface [0m[1m│[0m[1m Delay [0m[1m│[0m[1m Jitter [0m[1m│[0m[1m Packet Loss [0m[1m│[0m[1m Rate (Kbit) [0m[1m│[0m[1m Corruption [0m[1m│[0m
[1m├[0m[1m───────────[0m[1m┼[0m[1m───────[0m[1m┼[0m[1m────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m────────────[0m[1m┤[0m
│ eth2      │ 0s    │ 0s     │ 0.00%       │ 0           │ 0.00%      │
╰───────────┴───────┴────────┴─────────────┴─────────────┴────────────╯
```

### 10. on codespace (shell, exit 0)

```
sudo containerlab tools netem set -n clab-fabric-spine2 -i eth1 --loss 0
```

```
[1m╭[0m[1m───────────[0m[1m┬[0m[1m───────[0m[1m┬[0m[1m────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m────────────[0m[1m╮[0m
[1m│[0m[1m Interface [0m[1m│[0m[1m Delay [0m[1m│[0m[1m Jitter [0m[1m│[0m[1m Packet Loss [0m[1m│[0m[1m Rate (Kbit) [0m[1m│[0m[1m Corruption [0m[1m│[0m
[1m├[0m[1m───────────[0m[1m┼[0m[1m───────[0m[1m┼[0m[1m────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m────────────[0m[1m┤[0m
│ eth1      │ 0s    │ 0s     │ 0.00%       │ 0           │ 0.00%      │
╰───────────┴───────┴────────┴─────────────┴─────────────┴────────────╯
```

### 11. on leaf1 (shell, exit 0)

```
ps -eo args | grep -E 'frr/(bgpd|bfdd)' | grep -v grep
```

```
/usr/lib/frr/bgpd -A 127.0.0.1
```

### 12. on leaf1 (shell, exit 0)

```
/usr/lib/frr/bfdd -A 127.0.0.1 -d
```

```
2026/12/20 02:59:29 BFD: [YDG3W-JND95] FD Limit set: 1048576 is stupidly large.  Is this what you intended?  Consider using --limit-fds also limiting size to 100000
```

### 13. on leaf2 (shell, exit 0)

```
/usr/lib/frr/bfdd -A 127.0.0.1 -d
```

```
2026/12/20 02:59:31 BFD: [YDG3W-JND95] FD Limit set: 1048576 is stupidly large.  Is this what you intended?  Consider using --limit-fds also limiting size to 100000
```

### 14. on spine1 (shell, exit 0)

```
/usr/lib/frr/bfdd -A 127.0.0.1 -d
```

```
2026/12/20 02:59:33 BFD: [YDG3W-JND95] FD Limit set: 1048576 is stupidly large.  Is this what you intended?  Consider using --limit-fds also limiting size to 100000
```

### 15. on spine2 (shell, exit 0)

```
/usr/lib/frr/bfdd -A 127.0.0.1 -d
```

```
2026/12/20 02:59:35 BFD: [YDG3W-JND95] FD Limit set: 1048576 is stupidly large.  Is this what you intended?  Consider using --limit-fds also limiting size to 100000
```

### 16. on leaf1 (vtysh, exit 0)

```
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

```

Hello, this is FRRouting (version 10.4.1).
Copyright 1996-2005 Kunihiro Ishiguro, et al.

leaf1# configure terminal
leaf1(config)# bfd
leaf1(config-bfd)#  profile fast
leaf1(config-bfd-profile)#   transmit-interval 300
leaf1(config-bfd-profile)#   receive-interval 300
leaf1(config-bfd-profile)#   detect-multiplier 3
leaf1(config-bfd-profile)#  exit
leaf1(config-bfd)# exit
leaf1(config)# router bgp 65101
leaf1(config-router)#  neighbor 10.0.1.0 bfd profile fast
leaf1(config-router)#  neighbor 10.0.2.0 bfd profile fast
leaf1(config-router)#  neighbor 10.0.1.0 bfd strict hold-time 1
leaf1(config-router)#  neighbor 10.0.2.0 bfd strict hold-time 1
leaf1(config-router)# end
leaf1# 
```

### 17. on leaf2 (vtysh, exit 0)

```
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

```

Hello, this is FRRouting (version 10.4.1).
Copyright 1996-2005 Kunihiro Ishiguro, et al.

leaf2# configure terminal
leaf2(config)# bfd
leaf2(config-bfd)#  profile fast
leaf2(config-bfd-profile)#   transmit-interval 300
leaf2(config-bfd-profile)#   receive-interval 300
leaf2(config-bfd-profile)#   detect-multiplier 3
leaf2(config-bfd-profile)#  exit
leaf2(config-bfd)# exit
leaf2(config)# router bgp 65102
leaf2(config-router)#  neighbor 10.0.1.2 bfd profile fast
leaf2(config-router)#  neighbor 10.0.2.2 bfd profile fast
leaf2(config-router)#  neighbor 10.0.1.2 bfd strict hold-time 1
leaf2(config-router)#  neighbor 10.0.2.2 bfd strict hold-time 1
leaf2(config-router)# end
leaf2# 
```

### 18. on spine1 (vtysh, exit 0)

```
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

```

Hello, this is FRRouting (version 10.4.1).
Copyright 1996-2005 Kunihiro Ishiguro, et al.

spine1# configure terminal
spine1(config)# bfd
spine1(config-bfd)#  profile fast
spine1(config-bfd-profile)#   transmit-interval 300
spine1(config-bfd-profile)#   receive-interval 300
spine1(config-bfd-profile)#   detect-multiplier 3
spine1(config-bfd-profile)#  exit
spine1(config-bfd)# exit
spine1(config)# router bgp 65100
spine1(config-router)#  neighbor 10.0.1.1 bfd profile fast
spine1(config-router)#  neighbor 10.0.1.3 bfd profile fast
spine1(config-router)#  neighbor 10.0.1.1 bfd strict hold-time 1
spine1(config-router)#  neighbor 10.0.1.3 bfd strict hold-time 1
spine1(config-router)# end
spine1# 
```

### 19. on spine2 (vtysh, exit 0)

```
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

```

Hello, this is FRRouting (version 10.4.1).
Copyright 1996-2005 Kunihiro Ishiguro, et al.

spine2# configure terminal
spine2(config)# bfd
spine2(config-bfd)#  profile fast
spine2(config-bfd-profile)#   transmit-interval 300
spine2(config-bfd-profile)#   receive-interval 300
spine2(config-bfd-profile)#   detect-multiplier 3
spine2(config-bfd-profile)#  exit
spine2(config-bfd)# exit
spine2(config)# router bgp 65100
spine2(config-router)#  neighbor 10.0.2.1 bfd profile fast
spine2(config-router)#  neighbor 10.0.2.3 bfd profile fast
spine2(config-router)#  neighbor 10.0.2.1 bfd strict hold-time 1
spine2(config-router)#  neighbor 10.0.2.3 bfd strict hold-time 1
spine2(config-router)# end
spine2# 
```

### 20. on leaf1 (shell, exit 0)

```
vtysh -c 'show bfd peers brief'
```

```
Session count: 2
SessionId  LocalAddress                             PeerAddress                             Status         
=========  ============                             ===========                             ======         
1643393728 10.0.1.1                                 10.0.1.0                                up             
888911847  10.0.2.1                                 10.0.2.0                                up             
```

### 21. on leaf1 (shell, exit 0)

```
vtysh -c 'show bgp neighbors 10.0.2.0' | grep -A3 'BFD:'
```

```
  BFD: Type: single hop
  Detect Multiplier: 3, Min Rx interval: 300, Min Tx interval: 300
  Status: Up, Last update: 0:00:00:08
```

### 22. on codespace (shell, exit 0)

```
sudo containerlab tools netem set -n clab-fabric-leaf1 -i eth2 --loss 100
```

```
[1m╭[0m[1m───────────[0m[1m┬[0m[1m───────[0m[1m┬[0m[1m────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m────────────[0m[1m╮[0m
[1m│[0m[1m Interface [0m[1m│[0m[1m Delay [0m[1m│[0m[1m Jitter [0m[1m│[0m[1m Packet Loss [0m[1m│[0m[1m Rate (Kbit) [0m[1m│[0m[1m Corruption [0m[1m│[0m
[1m├[0m[1m───────────[0m[1m┼[0m[1m───────[0m[1m┼[0m[1m────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m────────────[0m[1m┤[0m
│ eth2      │ 0s    │ 0s     │ 100.00%     │ 0           │ 0.00%      │
╰───────────┴───────┴────────┴─────────────┴─────────────┴────────────╯
```

### 23. on codespace (shell, exit 0)

```
sudo containerlab tools netem set -n clab-fabric-spine2 -i eth1 --loss 100
```

```
[1m╭[0m[1m───────────[0m[1m┬[0m[1m───────[0m[1m┬[0m[1m────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m────────────[0m[1m╮[0m
[1m│[0m[1m Interface [0m[1m│[0m[1m Delay [0m[1m│[0m[1m Jitter [0m[1m│[0m[1m Packet Loss [0m[1m│[0m[1m Rate (Kbit) [0m[1m│[0m[1m Corruption [0m[1m│[0m
[1m├[0m[1m───────────[0m[1m┼[0m[1m───────[0m[1m┼[0m[1m────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m────────────[0m[1m┤[0m
│ eth1      │ 0s    │ 0s     │ 100.00%     │ 0           │ 0.00%      │
╰───────────┴───────┴────────┴─────────────┴─────────────┴────────────╯
```

### 24. on leaf1 (shell, exit 0)

```
vtysh -c 'show bfd peers brief'
```

```
Session count: 2
SessionId  LocalAddress                             PeerAddress                             Status         
=========  ============                             ===========                             ======         
1643393728 10.0.1.1                                 10.0.1.0                                up             
888911847  unknown                                  10.0.2.0                                down           
```

### 25. on leaf1 (shell, exit 0)

```
vtysh -c 'show bgp summary'
```

```

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 15
RIB entries 13, using 1664 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65100         6         8       15    0    0 00:00:51            4        7 spine1
10.0.2.0        4      65100         7         9        0    0    0 00:00:02      Connect        0 spine2

Total number of neighbors 2
```

### 26. on leaf1 (shell, exit 0)

```
vtysh -c 'show ip route 10.10.3.0/24'
```

```
Routing entry for 10.10.3.0/24
  Known via "bgp", distance 20, metric 0, best
  Last update 00:00:02 ago
  q 10.0.1.0, via Ethernet0, weight 1
```

### 27. on codespace (shell, exit 0)

```
make pingmesh
```

```
from\to   gpu1   gpu2   gpu3   gpu4   
gpu1      -      ok     ok     ok     
gpu2      ok     -      ok     ok     
gpu3      ok     ok     -      ok     
gpu4      ok     ok     ok     -      
```

### 28. on codespace (shell, exit 0)

```
sudo containerlab tools netem set -n clab-fabric-leaf1 -i eth2 --loss 0
```

```
[1m╭[0m[1m───────────[0m[1m┬[0m[1m───────[0m[1m┬[0m[1m────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m────────────[0m[1m╮[0m
[1m│[0m[1m Interface [0m[1m│[0m[1m Delay [0m[1m│[0m[1m Jitter [0m[1m│[0m[1m Packet Loss [0m[1m│[0m[1m Rate (Kbit) [0m[1m│[0m[1m Corruption [0m[1m│[0m
[1m├[0m[1m───────────[0m[1m┼[0m[1m───────[0m[1m┼[0m[1m────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m────────────[0m[1m┤[0m
│ eth2      │ 0s    │ 0s     │ 0.00%       │ 0           │ 0.00%      │
╰───────────┴───────┴────────┴─────────────┴─────────────┴────────────╯
```

### 29. on codespace (shell, exit 0)

```
sudo containerlab tools netem set -n clab-fabric-spine2 -i eth1 --loss 0
```

```
[1m╭[0m[1m───────────[0m[1m┬[0m[1m───────[0m[1m┬[0m[1m────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m─────────────[0m[1m┬[0m[1m────────────[0m[1m╮[0m
[1m│[0m[1m Interface [0m[1m│[0m[1m Delay [0m[1m│[0m[1m Jitter [0m[1m│[0m[1m Packet Loss [0m[1m│[0m[1m Rate (Kbit) [0m[1m│[0m[1m Corruption [0m[1m│[0m
[1m├[0m[1m───────────[0m[1m┼[0m[1m───────[0m[1m┼[0m[1m────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m─────────────[0m[1m┼[0m[1m────────────[0m[1m┤[0m
│ eth1      │ 0s    │ 0s     │ 0.00%       │ 0           │ 0.00%      │
╰───────────┴───────┴────────┴─────────────┴─────────────┴────────────╯
```

### 30. on leaf1 (shell, exit 0)

```
vtysh -c 'show bfd peers brief'
```

```
Session count: 2
SessionId  LocalAddress                             PeerAddress                             Status         
=========  ============                             ===========                             ======         
1643393728 10.0.1.1                                 10.0.1.0                                up             
888911847  10.0.2.1                                 10.0.2.0                                up             
```

### 31. on leaf1 (shell, exit 0)

```
vtysh -c 'show bgp summary'
```

```

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 19
RIB entries 15, using 1920 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65100         7        10       19    0    0 00:01:00            4        8 spine1
10.0.2.0        4      65100        13        16       19    0    0 00:00:02            4        8 spine2

Total number of neighbors 2
```

### 32. on leaf1 (shell, exit 0)

```
vtysh -c 'show ip route 10.10.3.0/24'
```

```
Routing entry for 10.10.3.0/24
  Known via "bgp", distance 20, metric 0, best
  Last update 00:00:01 ago
  q 10.0.1.0, via Ethernet0, weight 1
  q 10.0.2.0, via Ethernet4, weight 1
```

## Promises

- PASS: healthy fabric: every pair ok
- PASS: gray failure: some pairs lost
- PASS: gray failure: gpu1 to gpu2 still ok
- PASS: leaf1 Ethernet4 still up/up during the gray failure
- PASS: BGP to spine2 still Established during the gray failure
- PASS: route still has two next hops during the gray failure
- PASS: hold time is 180 seconds
- PASS: bgpd is running
- PASS: bfdd isn't running before the lab starts it
- PASS: two BFD sessions up on leaf1
- PASS: BGP neighbor shows the BFD profile timers
- PASS: BFD to spine2 down after the break
- PASS: BGP to spine2 dropped after the break
- PASS: route down to one next hop after the break
- PASS: the remaining next hop is through spine1
- PASS: with BFD: every pair ok while the link is still broken
- PASS: after repair: both BFD sessions up
- PASS: after repair: BGP to spine2 Established
- PASS: after repair: two next hops again

## Fabric check after the lab

```
Waiting for BGP (up to 300 seconds)...
PASS  leaf1 has 2 BGP sessions up
PASS  leaf2 has 2 BGP sessions up
PASS  spine1 has 2 BGP sessions up
PASS  spine2 has 2 BGP sessions up
PASS  gpu1 reaches gpu2 (10.10.2.11)
PASS  gpu1 reaches gpu3 (10.10.3.11)
PASS  gpu1 reaches gpu4 (10.10.4.11)
PASS  gpu2 reaches gpu3 (10.10.3.11)
PASS  leaf1 has 2 equal-cost paths to gpu3's subnet (ECMP)
All checks passed.
```

Lab 03 behaved as written.
