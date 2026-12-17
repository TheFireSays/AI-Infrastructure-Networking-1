# Troubleshooting demo results on leaf1

## Break 1: uplink shut down
```
$ config interface shutdown Ethernet0

$ show interfaces status Ethernet0
  Interface        Lanes    Speed    MTU    FEC         Alias    Vlan    Oper    Admin    Type    Asym PFC
-----------  -----------  -------  -----  -----  ------------  ------  ------  -------  ------  ----------
  Ethernet0  25,26,27,28     100G   9100    N/A  fortyGigE0/0  routed    down     down     N/A         N/A

$ vtysh -c 'show bgp summary'

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 12
RIB entries 13, using 1664 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65100         7         7        0    0    0 00:00:10       Active        0 spine1
10.0.2.0        4      65100         7         8       12    0    0 00:01:16            4        7 spine2

Total number of neighbors 2

$ vtysh -c 'show ip route 10.10.3.0/24'
Routing entry for 10.10.3.0/24
  Known via "bgp", distance 20, metric 0, best
  Last update 00:00:11 ago
    10.0.1.0, via Ethernet0 inactive, weight 1
  * 10.0.2.0, via Ethernet4, weight 1


$ config interface startup Ethernet0

$ vtysh -c 'show bgp summary'

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 16
RIB entries 15, using 1920 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65100        22        20       16    0    0 00:00:09            4        8 spine1
10.0.2.0        4      65100         7         9       16    0    0 00:01:37            4        8 spine2

Total number of neighbors 2

```

## Break 2: wrong neighbor AS number
```
$ vtysh -c 'configure terminal' -c 'router bgp 65101' -c 'neighbor 10.0.1.0 remote-as 65199'

$ vtysh -c 'show bgp summary'

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 17
RIB entries 13, using 1664 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65199        25        27        0    0    0 00:00:15         Idle        0 spine1
10.0.2.0        4      65100         7        10       17    0    0 00:01:52            4        7 spine2

Total number of neighbors 2

$ vtysh -c 'show bgp neighbors 10.0.1.0' | grep -iE 'BGP state|Last reset|notification|remote AS'
BGP neighbor is 10.0.1.0, remote AS 65199, local AS 65101, external link
  BGP state = Idle
    Notifications:          4          6
  Last reset 00:00:15,  Notification sent (OPEN Message Error/Bad Peer AS)
  Message received that caused BGP to send a NOTIFICATION:

$ show logging | grep -i bgp | tail -5
Dec 17 02:20:25.102431 leaf1 INFO #supervisord 2026-12-17 02:20:25,100 INFO spawned: 'bgpd' with pid 569
Dec 17 02:20:25.132964 leaf1 INFO #supervisord: bgpd 2026/12/17 02:20:25 BGP: [YDG3W-JND95] FD Limit set: 1048576 is stupidly large.  Is this what you intended?  Consider using --limit-fds also limiting size to 100000
Dec 17 02:20:25.177003 leaf1 INFO #supervisord: message repeated 2 times: [ bgpd 2026/12/17 02:20:25 BGP: [YDG3W-JND95] FD Limit set: 1048576 is stupidly large.  Is this what you intended?  Consider using --limit-fds also limiting size to 100000]
Dec 17 02:20:26.765891 leaf1 INFO #supervisord 2026-12-17 02:20:26,765 INFO success: bgpd entered RUNNING state, process has stayed up for > than 1 seconds (startsecs)
Dec 17 02:20:28.777570 leaf1 NOTICE #fpmsyncd: :- setWarmStartState: bgp warm start state changed to disabled

$ vtysh -c 'configure terminal' -c 'router bgp 65101' -c 'neighbor 10.0.1.0 remote-as 65100'

$ vtysh -c 'show bgp summary'

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 21
RIB entries 15, using 1920 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65100        31        34       21    0    0 00:00:05            4        8 spine1
10.0.2.0        4      65100         8        12       21    0    0 00:02:12            4        8 spine2

Total number of neighbors 2

```

## Break 3: wrong IP on an uplink
```
$ config interface ip remove Ethernet4 10.0.2.1/31

$ config interface ip add Ethernet4 10.0.2.5/31

$ ip -br addr show Ethernet4
Ethernet4        UNKNOWN        10.0.2.5/31 fe80::5c11:9ff:fe78:6bb5/64 

$ ping -c 2 -W 1 10.0.2.0
PING 10.0.2.0 (10.0.2.0) 56(84) bytes of data.

--- 10.0.2.0 ping statistics ---
2 packets transmitted, 0 received, 100% packet loss, time 1011ms


$ vtysh -c 'show bgp summary'

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 25
RIB entries 15, using 1920 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65100        31        35       25    0    0 00:00:23            4        7 spine1
10.0.2.0        4      65100         8        13       25    0    0 00:02:30            4        7 spine2

Total number of neighbors 2

$ config interface ip remove Ethernet4 10.0.2.5/31

$ config interface ip add Ethernet4 10.0.2.1/31

$ vtysh -c 'show bgp summary'

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 29
RIB entries 15, using 1920 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65100        31        36       29    0    0 00:00:44            4        8 spine1
10.0.2.0        4      65100         8        14       29    0    0 00:02:51            4        8 spine2

Total number of neighbors 2

```

## Break 4: BGP process stopped
```
$ supervisorctl stop bgpd
bgpd: stopped

$ vtysh -c 'show bgp summary'
bgpd is not running

$ supervisorctl status bgpd
bgpd                             STOPPED   Dec 17 02:23 AM

$ supervisorctl start bgpd
bgpd: started

$ vtysh -c 'show bgp summary'
% BGP instance not found

$ vtysh -c 'show running-config' | grep -A3 'router bgp'

# A freshly started bgpd has an empty config. Load the saved one:
$ vtysh -b
[2110|mgmtd] sending configuration
[2111|zebra] sending configuration
[2117|bgpd] sending configuration
[2127|staticd] sending configuration
Waiting for children to finish applying config...
[2111|zebra] done
[2110|mgmtd] done
[2117|bgpd] done
[2127|staticd] done

$ vtysh -c 'show bgp summary'

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 8
RIB entries 15, using 1920 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65100         6         6        8    0    0 00:00:24            4        8 spine1
10.0.2.0        4      65100         6         6        8    0    0 00:00:24            4        8 spine2

Total number of neighbors 2

```

## Counters while traffic flows
```
$ sonic-clear counters
Cleared counters


$ (on gpu1) ping -c 50 -i 0.05 -q 10.10.3.11
50 packets transmitted, 50 received, 0% packet loss, time 2500ms
rtt min/avg/max/mdev = 0.335/0.394/0.644/0.060 ms
$ show interfaces counters
Last cached time was 2026-12-17T02:23:54.736312
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U        0       N/A        N/A         0         0         0       50       N/A        N/A         0         0         0
  Ethernet4        U       50       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
  Ethernet8        U       50       N/A        N/A         0         0         0       50       N/A        N/A         0         0         0
 Ethernet12        U        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet16        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet20        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet24        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet28        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet32        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet36        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet40        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet44        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet48        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet52        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet56        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet60        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet64        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet68        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet72        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet76        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet80        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet84        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet88        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet92        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
 Ethernet96        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet100        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0
Ethernet104        X        0       N/A        N/A         0         0         0        0       N/A        N/A         0         0         0

$ show interfaces counters rif
     IFACE    RX_OK    RX_BPS    RX_PPS    RX_ERR    TX_OK    TX_BPS    TX_PPS    TX_ERR
----------  -------  --------  --------  --------  -------  --------  --------  --------
 Ethernet0        0       N/A       N/A         0        0       N/A       N/A         0
 Ethernet4        0       N/A       N/A         0        0       N/A       N/A         0
 Ethernet8        0       N/A       N/A         0        0       N/A       N/A         0
Ethernet12        0       N/A       N/A         0        0       N/A       N/A         0

```

## Tools on the GPU hosts
```
$ (on gpu1) traceroute -n -w 1 -q 1 10.10.3.11
traceroute to 10.10.3.11 (10.10.3.11), 30 hops max, 46 byte packets
 1  10.10.1.1  0.115 ms
 2  10.0.1.0  0.375 ms
 3  10.0.2.3  0.352 ms
 4  10.10.3.11  0.464 ms

$ (on gpu1) which iperf3 traceroute mtr tcpdump
/usr/bin/iperf3
/usr/bin/traceroute
/usr/sbin/mtr
/usr/sbin/tcpdump

$ (on gpu1) mtr -n -r -c 3 10.10.3.11
Start: 2026-12-17T02:24:01+0000
HOST: gpu1                        Loss%   Snt   Last   Avg  Best  Wrst StDev
  1.|-- 10.10.1.1                  0.0%     3    0.2   0.2   0.2   0.2   0.0
  2.|-- 10.0.1.0                   0.0%     3    0.3   0.3   0.3   0.3   0.0
  3.|-- 10.0.2.3                   0.0%     3    0.5   0.5   0.5   0.5   0.0
  4.|-- 10.10.3.11                 0.0%     3    0.6   0.6   0.5   0.6   0.0

$ (on gpu1) iperf3 -c 10.10.3.11 -t 3 -P 4 | tail -4
[SUM]   0.00-3.00   sec   895 MBytes  2.50 Gbits/sec  1109             sender
[SUM]   0.00-3.04   sec   889 MBytes  2.46 Gbits/sec                  receiver

iperf Done.

```
