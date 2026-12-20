# Cheatsheet command results on leaf1

SONiC build: build_version: '' sonic_os_version: 13 

## `show version`

exit code: 0

```

SONiC Software Version: SONiC.
SONiC OS Version: 13
Distribution: Debian 12.15
Kernel: 7.0.0-1018-aws
Build commit: d2d0e9de9
Build date: Tue Dec 15 15:17:22 UTC 2026
Built by: azureuser@e46bad0ec000000

Platform: x86_64-kvm_x86_64-r0
HwSKU: Force10-S6000
ASIC: vs
ASIC Count: 1
Serial Number: N/A
Model Number: N/A
Hardware Revision: N/A
Uptime: 02:58:46 up 37 min,  0 user,  load average: 2.55, 0.76, 0.26
Date: Sun 20 Dec 2026 02:58:46

Docker images:
REPOSITORY	TAG	IMAGE ID	SIZE
docker-sonic-vs	202511	(this lab switch)	-
```

## `cat /etc/sonic/sonic_version.yml`

exit code: 0

```
---
build_version: ''
asic_type: vs
commit_id: 'd2d0e9de9'
branch: '202511'
release: 'none'
build_date: Tue Dec 15 15:17:22 UTC 2026
build_number: 1308210
built_by: azureuser@e46bad0ec000000
sonic_os_version: 13
secure_boot_image: 'no'
debian_version: '12.15'
kernel_version: '7.0.0-1018-aws'
```

## `show platform summary`

exit code: 0

```
Platform: x86_64-kvm_x86_64-r0
HwSKU: Force10-S6000
ASIC: vs
ASIC Count: 1
Serial Number: N/A
Model Number: N/A
Hardware Revision: N/A
Switch Type: switch
```

## `show system-memory`

exit code: 0

```
               total        used        free      shared  buff/cache   available
Mem:           15701        1778       11993          46        2310       13922
Swap:           3071           0        3071
```

## `show uptime`

exit code: 0

```
up 37 minutes
```

## `show feature status`

exit code: 0

```
Feature     State
----------  -------
bgp         enabled
database    enabled
dhcp_relay  enabled
lldp        enabled
macsec      enabled
nat         enabled
swss        enabled
teamd       enabled
```

## `show services`

exit code: 0

```
docker-fpm-frr:latest	bgp	docker
---------------------------
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root           1  0.0  0.0   4204  3500 pts/0    Ss+  02:58   0:00 /bin/bash
root          59  1.5  0.2  42272 36884 ?        Ss   02:58   0:00 /usr/bin/python3 /usr/local/bin/supervisord
root         112  1.9  0.0 230040  5072 ?        Sl   02:58   0:00 /usr/sbin/rsyslogd -n
root         117  1.5  0.1 125312 19008 ?        Sl   02:58   0:00 /usr/bin/redis-server 127.0.0.1:6379
root         152  0.6  0.1 2702396 22116 ?       Sl   02:58   0:00 /usr/bin/syncd -u -s -B null -l -p /usr/share/sonic/hwsku/sai.profile
root         178  0.0  0.0 101028  9468 ?        Sl   02:58   0:00 /usr/bin/portsyncd
root         181 38.6  0.2 249260 35572 ?        Sl   02:58   0:12 /usr/bin/orchagent -d /var/log/swss -b 8192 -s -m 0e:bd:cc:bf:8c:5a
root         327  0.0  0.0 101324  9532 ?        Sl   02:58   0:00 /usr/bin/coppmgrd
root         332  0.0  0.0 100992  9408 ?        Sl   02:58   0:00 /usr/bin/neighsyncd
root         335  0.0  0.0 101060  9440 ?        Sl   02:58   0:00 /usr/bin/fdbsyncd
root         338  0.0  0.0 104980 10468 ?        Sl   02:58   0:00 /usr/bin/teamsyncd
root         341  0.0  0.0 109540  9704 ?        Sl   02:58   0:00 /usr/bin/fpmsyncd
root         357  0.0  0.0 101316  9652 ?        Sl   02:58   0:00 /usr/bin/teammgrd
root         362  0.0  0.0 101432  9772 ?        Sl   02:58   0:00 /usr/bin/vrfmgrd
root         379  0.0  0.0 101284  9720 ?        Sl   02:58   0:00 /usr/bin/portmgrd
root         516  0.0  0.0 101348  9792 ?        Sl   02:58   0:00 /usr/bin/intfmgrd
frr          549  0.2  0.1 215288 18596 ?        Sl   02:58   0:00 /usr/lib/frr/bgpd -A 127.0.0.1
root         554  0.0  0.0 101336  9736 ?        Sl   02:58   0:00 /usr/bin/vlanmgrd
frr          575  0.8  0.0 642388 14168 ?        Sl   02:58   0:00 /usr/lib/frr/zebra -A 127.0.0.1 -s 90000000 -M dplane_fpm_sonic --asic-offload=notify_on_offload
frr          584  0.2  0.0  18832 12100 ?        S    02:58   0:00 /usr/lib/frr/mgmtd -A 127.0.0.1
frr          602  0.0  0.0  15460  8472 ?        S    02:58   0:00 /usr/lib/frr/staticd -A 127.0.0.1
root         768  0.0  0.0 101544  9772 ?        Sl   02:58   0:00 /usr/bin/buffermgrd -l /usr/share/sonic/hwsku/pg_profile_lookup.ini
```

## `supervisorctl status`

exit code: 3

```
arp_update                       STOPPED   Not started
bgpd                             RUNNING   pid 549, uptime 0:00:18
buffermgrd                       RUNNING   pid 768, uptime 0:00:11
coppmgrd                         RUNNING   pid 327, uptime 0:00:31
fabricmgrd                       RUNNING   pid 820, uptime 0:00:03
fdbsyncd                         RUNNING   pid 335, uptime 0:00:29
fpmsyncd                         RUNNING   pid 341, uptime 0:00:26
gbsyncd                          STOPPED   Not started
gearsyncd                        STOPPED   Not started
intfmgrd                         RUNNING   pid 516, uptime 0:00:19
mgmtd                            RUNNING   pid 584, uptime 0:00:15
natmgrd                          RUNNING   pid 797, uptime 0:00:06
natsyncd                         RUNNING   pid 812, uptime 0:00:05
nbrmgrd                          RUNNING   pid 784, uptime 0:00:10
neighsyncd                       RUNNING   pid 332, uptime 0:00:30
orchagent                        RUNNING   pid 181, uptime 0:00:33
pathd                            STOPPED   Not started
portmgrd                         RUNNING   pid 379, uptime 0:00:21
portsyncd                        RUNNING   pid 178, uptime 0:00:34
redis-chassis                    STOPPED   Not started
redis-server                     RUNNING   pid 117, uptime 0:00:37
restore_neighbors                STOPPED   Not started
rsyslogd                         RUNNING   pid 112, uptime 0:00:38
sflowmgrd                        RUNNING   pid 794, uptime 0:00:08
start.sh                         EXITED    Dec 20 02:58 AM
```

## `show logging | tail -20`

exit code: 0

```
Dec 20 02:58:43.208619 leaf1 INFO #supervisord 2026-12-20 02:58:43,208 INFO success: natsyncd entered RUNNING state, process has stayed up for > than 1 seconds (startsecs)
Dec 20 02:58:43.209412 leaf1 INFO #supervisord: start.sh natsyncd: started
Dec 20 02:58:43.328717 leaf1 INFO #supervisord 2026-12-20 02:58:43,328 INFO spawned: 'tunnelmgrd' with pid 815
Dec 20 02:58:43.334722 leaf1 NOTICE #tunnelmgrd: :- main: --- Starting Tunnelmgrd ---
Dec 20 02:58:43.339801 leaf1 INFO #supervisord: tunnelmgrd delete tunnel "tun0" failed: No such device
Dec 20 02:58:43.339920 leaf1 NOTICE #tunnelmgrd: :- main: starting main loop
Dec 20 02:58:43.339980 leaf1 NOTICE #tunnelmgrd: :- doLpbkIntfTask: Loopback intf Loopback0 saved 10.255.0.11/32
Dec 20 02:58:44.340924 leaf1 INFO #supervisord 2026-12-20 02:58:44,340 INFO success: tunnelmgrd entered RUNNING state, process has stayed up for > than 1 seconds (startsecs)
Dec 20 02:58:44.341889 leaf1 INFO #supervisord: start.sh tunnelmgrd: started
Dec 20 02:58:44.461133 leaf1 INFO #supervisord 2026-12-20 02:58:44,460 INFO spawned: 'fabricmgrd' with pid 820
Dec 20 02:58:44.466972 leaf1 NOTICE #fabricmgrd: :- main: --- Starting fabricmgrd ---
Dec 20 02:58:43.899225 leaf1 NOTICE #syncd: message repeated 5 times: [ :- get: get switch attr: SAI_SWITCH_ATTR_FDB_AGING_TIME]
Dec 20 02:58:44.830276 leaf1 NOTICE #syncd: :- asyncOnLinkMsg: received RTM_NEWLINK ifname: dummy, ifflags: 0x100c3, ifindex: 41
Dec 20 02:58:44.900324 leaf1 NOTICE #syncd: :- get: get switch attr: SAI_SWITCH_ATTR_FDB_AGING_TIME
Dec 20 02:58:45.133252 leaf1 INFO #supervisord: orchagent <!--XSUPERVISOR:BEGIN-->heartbeat<!--XSUPERVISOR:END-->
Dec 20 02:58:46.134359 leaf1 INFO #supervisord 2026-12-20 02:58:46,134 INFO success: fabricmgrd entered RUNNING state, process has stayed up for > than 1 seconds (startsecs)
Dec 20 02:58:46.135518 leaf1 INFO #supervisord: start.sh fabricmgrd: started
Dec 20 02:58:46.257151 leaf1 INFO #supervisord: start.sh rebootbackend: ERROR (no such process)
Dec 20 02:58:46.282513 leaf1 INFO #supervisord 2026-12-20 02:58:46,282 WARN exited: start.sh (exit status 1; not expected)
Dec 20 02:58:47.214326 leaf1 NOTICE #natsyncd: :- isPortInitDone: PORT_INIT_DONE : 1 0
```

## `show logging bgpd | tail -10`

exit code: 0

```
Dec 20 02:58:29.334633 leaf1 INFO #supervisord 2026-12-20 02:58:29,334 INFO spawned: 'bgpd' with pid 549
Dec 20 02:58:29.357230 leaf1 INFO #supervisord: bgpd 2026/12/20 02:58:29 BGP: [YDG3W-JND95] FD Limit set: 1048576 is stupidly large.  Is this what you intended?  Consider using --limit-fds also limiting size to 100000
Dec 20 02:58:30.651568 leaf1 INFO #supervisord 2026-12-20 02:58:30,651 INFO success: bgpd entered RUNNING state, process has stayed up for > than 1 seconds (startsecs)
Dec 20 02:58:29.400566 leaf1 INFO #supervisord: message repeated 2 times: [ bgpd 2026/12/20 02:58:29 BGP: [YDG3W-JND95] FD Limit set: 1048576 is stupidly large.  Is this what you intended?  Consider using --limit-fds also limiting size to 100000]
```

## `counterpoll show`

exit code: 0

```
Type                        Interval (in ms)    Status
--------------------------  ------------------  --------
QUEUE_STAT                  default (10000)     enable
PORT_STAT                   default (1000)      enable
RIF_STAT                    default (1000)      enable
QUEUE_WATERMARK_STAT        default (60000)     enable
PG_WATERMARK_STAT           default (60000)     enable
PG_DROP_STAT                default (10000)     enable
BUFFER_POOL_WATERMARK_STAT  default (60000)     enable
```

## `show interfaces status`

exit code: 0

```
  Interface            Lanes    Speed    MTU    FEC           Alias    Vlan    Oper    Admin    Type    Asym PFC
-----------  ---------------  -------  -----  -----  --------------  ------  ------  -------  ------  ----------
  Ethernet0      25,26,27,28      10G   9100    N/A    fortyGigE0/0  routed      up       up     N/A         N/A
  Ethernet4      29,30,31,32      10G   9100    N/A    fortyGigE0/4  routed      up       up     N/A         N/A
  Ethernet8      33,34,35,36      10G   9100    N/A    fortyGigE0/8  routed      up       up     N/A         N/A
 Ethernet12      37,38,39,40      10G   9100    N/A   fortyGigE0/12  routed      up       up     N/A         N/A
 Ethernet16      45,46,47,48     100G   9100    N/A   fortyGigE0/16  routed    down     down     N/A         N/A
 Ethernet20      41,42,43,44     100G   9100    N/A   fortyGigE0/20  routed    down     down     N/A         N/A
 Ethernet24          1,2,3,4     100G   9100    N/A   fortyGigE0/24  routed    down     down     N/A         N/A
 Ethernet28          5,6,7,8     100G   9100    N/A   fortyGigE0/28  routed    down     down     N/A         N/A
 Ethernet32      13,14,15,16     100G   9100    N/A   fortyGigE0/32  routed    down     down     N/A         N/A
 Ethernet36       9,10,11,12     100G   9100    N/A   fortyGigE0/36  routed    down     down     N/A         N/A
 Ethernet40      17,18,19,20     100G   9100    N/A   fortyGigE0/40  routed    down     down     N/A         N/A
 Ethernet44      21,22,23,24     100G   9100    N/A   fortyGigE0/44  routed    down     down     N/A         N/A
 Ethernet48      53,54,55,56     100G   9100    N/A   fortyGigE0/48  routed    down     down     N/A         N/A
 Ethernet52      49,50,51,52     100G   9100    N/A   fortyGigE0/52  routed    down     down     N/A         N/A
 Ethernet56      57,58,59,60     100G   9100    N/A   fortyGigE0/56  routed    down     down     N/A         N/A
 Ethernet60      61,62,63,64     100G   9100    N/A   fortyGigE0/60  routed    down     down     N/A         N/A
 Ethernet64      69,70,71,72     100G   9100    N/A   fortyGigE0/64  routed    down     down     N/A         N/A
 Ethernet68      65,66,67,68     100G   9100    N/A   fortyGigE0/68  routed    down     down     N/A         N/A
 Ethernet72      73,74,75,76     100G   9100    N/A   fortyGigE0/72  routed    down     down     N/A         N/A
 Ethernet76      77,78,79,80     100G   9100    N/A   fortyGigE0/76  routed    down     down     N/A         N/A
 Ethernet80  109,110,111,112     100G   9100    N/A   fortyGigE0/80  routed    down     down     N/A         N/A
 Ethernet84  105,106,107,108     100G   9100    N/A   fortyGigE0/84  routed    down     down     N/A         N/A
 Ethernet88  113,114,115,116     100G   9100    N/A   fortyGigE0/88  routed    down     down     N/A         N/A
```

## `show interfaces description`

exit code: 0

```
  Interface    Oper    Admin           Alias    Description
-----------  ------  -------  --------------  -------------
  Ethernet0      up       up    fortyGigE0/0            N/A
  Ethernet4      up       up    fortyGigE0/4            N/A
  Ethernet8      up       up    fortyGigE0/8            N/A
 Ethernet12      up       up   fortyGigE0/12            N/A
 Ethernet16    down     down   fortyGigE0/16            N/A
 Ethernet20    down     down   fortyGigE0/20            N/A
 Ethernet24    down     down   fortyGigE0/24            N/A
 Ethernet28    down     down   fortyGigE0/28            N/A
 Ethernet32    down     down   fortyGigE0/32            N/A
 Ethernet36    down     down   fortyGigE0/36            N/A
 Ethernet40    down     down   fortyGigE0/40            N/A
 Ethernet44    down     down   fortyGigE0/44            N/A
 Ethernet48    down     down   fortyGigE0/48            N/A
 Ethernet52    down     down   fortyGigE0/52            N/A
 Ethernet56    down     down   fortyGigE0/56            N/A
 Ethernet60    down     down   fortyGigE0/60            N/A
 Ethernet64    down     down   fortyGigE0/64            N/A
 Ethernet68    down     down   fortyGigE0/68            N/A
 Ethernet72    down     down   fortyGigE0/72            N/A
 Ethernet76    down     down   fortyGigE0/76            N/A
 Ethernet80    down     down   fortyGigE0/80            N/A
 Ethernet84    down     down   fortyGigE0/84            N/A
 Ethernet88    down     down   fortyGigE0/88            N/A
```

## `show interfaces counters`

exit code: 0

```
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U       19       N/A        N/A         0         0         0       29       N/A        N/A         0         0         0
  Ethernet4        U       15       N/A        N/A         0         4         0       25       N/A        N/A         0         0         0
  Ethernet8        U       13       N/A        N/A         0         4         0       19       N/A        N/A         0         0         0
 Ethernet12        U       11       N/A        N/A         0         8         0       16       N/A        N/A         0         0         0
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
```

## `show interfaces counters errors`

exit code: 0

```
      IFACE    STATE    RX_ERR    RX_DRP    RX_OVR    TX_ERR    TX_DRP    TX_OVR
-----------  -------  --------  --------  --------  --------  --------  --------
  Ethernet0        U         0         0         0         0         0         0
  Ethernet4        U         0         4         0         0         0         0
  Ethernet8        U         0         4         0         0         0         0
 Ethernet12        U         0         8         0         0         0         0
 Ethernet16        X         0         0         0         0         0         0
 Ethernet20        X         0         0         0         0         0         0
 Ethernet24        X         0         0         0         0         0         0
 Ethernet28        X         0         0         0         0         0         0
 Ethernet32        X         0         0         0         0         0         0
 Ethernet36        X         0         0         0         0         0         0
 Ethernet40        X         0         0         0         0         0         0
 Ethernet44        X         0         0         0         0         0         0
 Ethernet48        X         0         0         0         0         0         0
 Ethernet52        X         0         0         0         0         0         0
 Ethernet56        X         0         0         0         0         0         0
 Ethernet60        X         0         0         0         0         0         0
 Ethernet64        X         0         0         0         0         0         0
 Ethernet68        X         0         0         0         0         0         0
 Ethernet72        X         0         0         0         0         0         0
 Ethernet76        X         0         0         0         0         0         0
 Ethernet80        X         0         0         0         0         0         0
 Ethernet84        X         0         0         0         0         0         0
 Ethernet88        X         0         0         0         0         0         0
```

## `show interfaces counters rif`

exit code: 0

```
     IFACE    RX_OK    RX_BPS    RX_PPS    RX_ERR    TX_OK    TX_BPS    TX_PPS    TX_ERR
----------  -------  --------  --------  --------  -------  --------  --------  --------
 Ethernet0        0       N/A       N/A         0        0       N/A       N/A         0
 Ethernet4        0       N/A       N/A         0        0       N/A       N/A         0
 Ethernet8        0       N/A       N/A         0        0       N/A       N/A         0
Ethernet12        0       N/A       N/A         0        0       N/A       N/A         0
```

## `show interfaces transceiver presence`

exit code: 0

```
Port         Presence
-----------  -----------
Ethernet0    Not present
Ethernet4    Not present
Ethernet8    Not present
Ethernet12   Not present
Ethernet16   Not present
Ethernet20   Not present
Ethernet24   Not present
Ethernet28   Not present
Ethernet32   Not present
Ethernet36   Not present
Ethernet40   Not present
Ethernet44   Not present
Ethernet48   Not present
Ethernet52   Not present
Ethernet56   Not present
Ethernet60   Not present
Ethernet64   Not present
Ethernet68   Not present
Ethernet72   Not present
Ethernet76   Not present
Ethernet80   Not present
Ethernet84   Not present
Ethernet88   Not present
```

## `show ip interfaces`

exit code: 0

```
Interface    Master    IPv4 address/mask    Admin/Oper    BGP Neighbor    Neighbor IP
-----------  --------  -------------------  ------------  --------------  -------------
Ethernet0              10.0.1.1/31          up/up         N/A             N/A
Ethernet4              10.0.2.1/31          up/up         N/A             N/A
Ethernet8              10.10.1.1/24         up/up         N/A             N/A
Ethernet12             10.10.2.1/24         up/up         N/A             N/A
Loopback0              10.255.0.11/32       up/up         N/A             N/A
eth0                   172.20.20.9/24       up/up         N/A             N/A
lo                     127.0.0.1/8          up/up         N/A             N/A
```

## `ip -br addr`

exit code: 0

```
lo               UNKNOWN        127.0.0.1/8 ::1/128 
eth0@if5         UP             172.20.20.9/24 3fff:172:20:20::9/64 fe80::cbd:ccff:febf:8c5a/64 
Ethernet0        UNKNOWN        10.0.1.1/31 fe80::cbd:ccff:febf:8c5a/64 
Ethernet4        UNKNOWN        10.0.2.1/31 fe80::cbd:ccff:febf:8c5a/64 
Ethernet8        UNKNOWN        10.10.1.1/24 fe80::cbd:ccff:febf:8c5a/64 
Ethernet12       UNKNOWN        10.10.2.1/24 fe80::cbd:ccff:febf:8c5a/64 
Ethernet24       DOWN           
Ethernet28       DOWN           
eth3@if10        UP             
Ethernet36       DOWN           
Ethernet32       DOWN           
eth1@if11        UP             
Ethernet40       DOWN           
Ethernet44       DOWN           
Ethernet20       DOWN           
eth2@if15        UP             
Ethernet16       DOWN           
Ethernet52       DOWN           
Ethernet48       DOWN           
eth4@if19        UP             
Ethernet56       DOWN           
Ethernet60       DOWN           
Ethernet68       DOWN           
Ethernet64       DOWN           
Ethernet72       DOWN           
```

## `show ip interface`

exit code: 0

```
Interface    Master    IPv4 address/mask    Admin/Oper    BGP Neighbor    Neighbor IP
-----------  --------  -------------------  ------------  --------------  -------------
Ethernet0              10.0.1.1/31          up/up         N/A             N/A
Ethernet4              10.0.2.1/31          up/up         N/A             N/A
Ethernet8              10.10.1.1/24         up/up         N/A             N/A
Ethernet12             10.10.2.1/24         up/up         N/A             N/A
Loopback0              10.255.0.11/32       up/up         N/A             N/A
eth0                   172.20.20.9/24       up/up         N/A             N/A
lo                     127.0.0.1/8          up/up         N/A             N/A
```

## `show ipv6 interfaces`

exit code: 0

```
Interface    Master    IPv6 address/mask                       Admin/Oper    BGP Neighbor    Neighbor IP
-----------  --------  --------------------------------------  ------------  --------------  -------------
Bridge                 fe80::cbd:ccff:febf:8c5a%Bridge/64      up/up         N/A             N/A
Ethernet0              fe80::cbd:ccff:febf:8c5a%Ethernet0/64   up/up         N/A             N/A
Ethernet4              fe80::cbd:ccff:febf:8c5a%Ethernet4/64   up/up         N/A             N/A
Ethernet8              fe80::cbd:ccff:febf:8c5a%Ethernet8/64   up/up         N/A             N/A
Ethernet12             fe80::cbd:ccff:febf:8c5a%Ethernet12/64  up/up         N/A             N/A
Loopback0              fe80::1070:aaff:fee2:30ca%Loopback0/64  up/up         N/A             N/A
dummy        Bridge    fe80::3857:75ff:fec7:4a88%dummy/64      up/up         N/A             N/A
eth0                   3fff:172:20:20::9/64                    up/up         N/A             N/A
                       fe80::cbd:ccff:febf:8c5a%eth0/64                      N/A             N/A
lo                     ::1/128                                 up/up         N/A             N/A
```

## `show lldp table`

exit code: 0

```
/usr/local/bin/docker: line 17: exec: lldpctl: not found
```

## `show lldp neighbors`

exit code: 0

```
/usr/local/bin/docker: line 17: exec: lldpctl: not found
```

## `show arp`

exit code: 0

```
Address     MacAddress         Iface       Vlan
----------  -----------------  ----------  ------
10.0.1.0    5a:9a:e8:65:7a:d7  Ethernet0   -
10.0.2.0    06:64:66:3e:a2:12  Ethernet4   -
10.10.1.11  aa:c1:ab:22:68:19  Ethernet8   -
10.10.2.11  aa:c1:ab:43:2b:6a  Ethernet12  -
Total number of entries 4 
```

## `show ndp`

exit code: 0

```
Address    MacAddress    Iface    Vlan    Status
---------  ------------  -------  ------  --------
Total number of entries 0 
```

## `show mac`

exit code: 0

```
No.    Vlan    MacAddress    Port    Type
-----  ------  ------------  ------  ------
Total number of entries 0
```

## `show vlan brief`

exit code: 0

```
+-----------+--------------+---------+----------------+-------------+
| VLAN ID   | IP Address   | Ports   | Port Tagging   | Proxy ARP   |
+===========+==============+=========+================+=============+
+-----------+--------------+---------+----------------+-------------+
```

## `show interfaces portchannel`

exit code: 0

```
Flags: A - active, I - inactive, Up - up, Dw - Down, N/A - not available,
       S - selected, D - deselected, * - not synced
No.    Team Dev    Protocol    Ports
-----  ----------  ----------  -------
```

## `portstat`

exit code: 0

```
      IFACE    STATE    RX_OK    RX_BPS    RX_UTIL    RX_ERR    RX_DRP    RX_OVR    TX_OK    TX_BPS    TX_UTIL    TX_ERR    TX_DRP    TX_OVR
-----------  -------  -------  --------  ---------  --------  --------  --------  -------  --------  ---------  --------  --------  --------
  Ethernet0        U       19       N/A        N/A         0         0         0       29       N/A        N/A         0         0         0
  Ethernet4        U       15       N/A        N/A         0         4         0       25       N/A        N/A         0         0         0
  Ethernet8        U       13       N/A        N/A         0         4         0       19       N/A        N/A         0         0         0
 Ethernet12        U       11       N/A        N/A         0         8         0       16       N/A        N/A         0         0         0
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
```

## `intfstat`

exit code: 0

```
     IFACE    RX_OK    RX_BPS    RX_PPS    RX_ERR    TX_OK    TX_BPS    TX_PPS    TX_ERR
----------  -------  --------  --------  --------  -------  --------  --------  --------
 Ethernet0        0       N/A       N/A         0        0       N/A       N/A         0
 Ethernet4        0       N/A       N/A         0        0       N/A       N/A         0
 Ethernet8        0       N/A       N/A         0        0       N/A       N/A         0
Ethernet12        0       N/A       N/A         0        0       N/A       N/A         0
```

## `sonic-clear counters`

exit code: 0

```
Cleared counters
```

## `config interface mtu Ethernet16 9000 && show interfaces status Ethernet16`

exit code: 0

```
  Interface        Lanes    Speed    MTU    FEC          Alias    Vlan    Oper    Admin    Type    Asym PFC
-----------  -----------  -------  -----  -----  -------------  ------  ------  -------  ------  ----------
 Ethernet16  45,46,47,48     100G   9000    N/A  fortyGigE0/16  routed    down     down     N/A         N/A
```

## `config interface mtu Ethernet16 9100`

exit code: 0

```

```

## `config interface ip add Ethernet16 192.168.99.1/24 && config interface startup Ethernet16 && show ip interfaces | grep Ethernet16`

exit code: 0

```
Ethernet16             192.168.99.1/24      up/up         N/A             N/A
```

## `config interface ip remove Ethernet16 192.168.99.1/24 && config interface shutdown Ethernet16`

exit code: 0

```

```

## `show runningconfiguration all | head -40`

exit code: 0

```
{
    "BREAKOUT_CFG": {
        "Ethernet0": {
            "brkout_mode": "1x100G[40G]"
        },
        "Ethernet100": {
            "brkout_mode": "1x100G[40G]"
        },
        "Ethernet104": {
            "brkout_mode": "1x100G[40G]"
        },
        "Ethernet108": {
            "brkout_mode": "1x100G[40G]"
        },
        "Ethernet112": {
            "brkout_mode": "1x100G[40G]"
        },
        "Ethernet116": {
            "brkout_mode": "1x100G[40G]"
        },
        "Ethernet12": {
            "brkout_mode": "1x100G[40G]"
        },
        "Ethernet120": {
            "brkout_mode": "1x100G[40G]"
```

## `show runningconfiguration bgp`

exit code: 0

```
Building configuration...

Current configuration:
!
frr version 10.4.1
frr defaults traditional
hostname leaf1
service integrated-vtysh-config
!
router bgp 65101
 bgp router-id 10.255.0.11
 no bgp ebgp-requires-policy
 neighbor 10.0.1.0 remote-as 65100
 neighbor 10.0.1.0 description spine1
 neighbor 10.0.2.0 remote-as 65100
 neighbor 10.0.2.0 description spine2
 !
 address-family ipv4 unicast
  network 10.10.1.0/24
  network 10.10.2.0/24
  network 10.255.0.11/32
  maximum-paths 8
 exit-address-family
exit
!
```

## `show runningconfiguration interfaces`

exit code: 0

```
{
    "Ethernet0": {},
    "Ethernet12": {},
    "Ethernet4": {},
    "Ethernet8": {},
    "Ethernet0|10.0.1.1/31": {},
    "Ethernet12|10.10.2.1/24": {},
    "Ethernet4|10.0.2.1/31": {},
    "Ethernet8|10.10.1.1/24": {}
}
```

## `show runningconfiguration ports Ethernet0`

exit code: 0

```
{
    "Ethernet0": {
        "admin_status": "up",
        "alias": "fortyGigE0/0",
        "index": "0",
        "lanes": "25,26,27,28",
        "speed": "100000",
        "subport": "0"
    }
}
```

## `sonic-db-cli CONFIG_DB keys 'INTERFACE|*'`

exit code: 0

```
INTERFACE|Ethernet12
INTERFACE|Ethernet8|10.10.1.1/24
INTERFACE|Ethernet0
INTERFACE|Ethernet8
INTERFACE|Ethernet4|10.0.2.1/31
INTERFACE|Ethernet12|10.10.2.1/24
INTERFACE|Ethernet0|10.0.1.1/31
INTERFACE|Ethernet4
```

## `sonic-db-cli CONFIG_DB hgetall 'PORT|Ethernet0'`

exit code: 0

```
{'alias': 'fortyGigE0/0', 'index': '0', 'lanes': '25,26,27,28', 'speed': '100000', 'subport': '0', 'admin_status': 'up'}
```

## `sonic-db-cli APPL_DB hgetall 'PORT_TABLE:Ethernet0'`

exit code: 0

```
{'alias': 'fortyGigE0/0', 'index': '0', 'lanes': '25,26,27,28', 'speed': '100000', 'subport': '0', 'oper_status': 'up', 'flap_count': '1', 'mtu': '9100', 'admin_status': 'up', 'last_up_time': 'Sun Dec 20 02:58:36 2026'}
```

## `sonic-db-cli STATE_DB hgetall 'PORT_TABLE|Ethernet0'`

exit code: 0

```
{'state': 'ok', 'netdev_oper_status': 'up', 'admin_status': 'up', 'mtu': '9100', 'supported_speeds': '', 'host_tx_ready': 'false', 'speed': '10000', 'fec': 'N/A'}
```

## `sonic-db-cli APPL_DB keys 'ROUTE_TABLE:10.10.*'`

exit code: 0

```
ROUTE_TABLE:10.10.2.0/24
ROUTE_TABLE:10.10.4.0/24
ROUTE_TABLE:10.10.3.0/24
ROUTE_TABLE:10.10.1.0/24
```

## `sonic-db-cli ASIC_DB keys '*ROUTE_ENTRY*' | head`

exit code: 0

```
ASIC_STATE:SAI_OBJECT_TYPE_ROUTE_ENTRY:{"dest":"10.10.2.1/32","switch_id":"oid:0x21000000000000","vr":"oid:0x3000000000006"}
ASIC_STATE:SAI_OBJECT_TYPE_ROUTE_ENTRY:{"dest":"10.0.1.1/32","switch_id":"oid:0x21000000000000","vr":"oid:0x3000000000006"}
ASIC_STATE:SAI_OBJECT_TYPE_ROUTE_ENTRY:{"dest":"10.255.0.2/32","switch_id":"oid:0x21000000000000","vr":"oid:0x3000000000006"}
ASIC_STATE:SAI_OBJECT_TYPE_ROUTE_ENTRY:{"dest":"10.0.2.1/32","switch_id":"oid:0x21000000000000","vr":"oid:0x3000000000006"}
ASIC_STATE:SAI_OBJECT_TYPE_ROUTE_ENTRY:{"dest":"fe80::/10","switch_id":"oid:0x21000000000000","vr":"oid:0x3000000000006"}
ASIC_STATE:SAI_OBJECT_TYPE_ROUTE_ENTRY:{"dest":"10.10.1.1/32","switch_id":"oid:0x21000000000000","vr":"oid:0x3000000000006"}
ASIC_STATE:SAI_OBJECT_TYPE_ROUTE_ENTRY:{"dest":"10.10.3.0/24","switch_id":"oid:0x21000000000000","vr":"oid:0x3000000000006"}
ASIC_STATE:SAI_OBJECT_TYPE_ROUTE_ENTRY:{"dest":"10.10.1.0/24","switch_id":"oid:0x21000000000000","vr":"oid:0x3000000000006"}
ASIC_STATE:SAI_OBJECT_TYPE_ROUTE_ENTRY:{"dest":"10.10.2.0/24","switch_id":"oid:0x21000000000000","vr":"oid:0x3000000000006"}
ASIC_STATE:SAI_OBJECT_TYPE_ROUTE_ENTRY:{"dest":"10.255.0.12/32","switch_id":"oid:0x21000000000000","vr":"oid:0x3000000000006"}
```

## `show ip route`

exit code: 0

```
Codes: K - kernel route, C - connected, S - static, R - RIP,
       O - OSPF, I - IS-IS, B - BGP, E - EIGRP, N - NHRP,
       T - Table, v - VNC, V - VNC-Direct, A - Babel, D - SHARP,
       F - PBR, f - OpenFabric,
       > - selected route, * - FIB route, q - queued route, r - rejected route

K>*0.0.0.0/0 [0/0] via 172.20.20.1, eth0, 00:00:26
C>*10.0.1.0/31 is directly connected, Ethernet0, 00:00:26
C>*10.0.2.0/31 is directly connected, Ethernet4, 00:00:26
C>*10.10.1.0/24 is directly connected, Ethernet8, 00:00:26
C>*10.10.2.0/24 is directly connected, Ethernet12, 00:00:26
B>*10.10.3.0/24 [20/0] via 10.0.1.0, Ethernet0, 00:00:19
  *                    via 10.0.2.0, Ethernet4, 00:00:19
B>*10.10.4.0/24 [20/0] via 10.0.1.0, Ethernet0, 00:00:19
  *                    via 10.0.2.0, Ethernet4, 00:00:19
B>*10.255.0.1/32 [20/0] via 10.0.1.0, Ethernet0, 00:00:19
B>*10.255.0.2/32 [20/0] via 10.0.2.0, Ethernet4, 00:00:19
C>*10.255.0.11/32 is directly connected, Loopback0, 00:00:26
B>*10.255.0.12/32 [20/0] via 10.0.1.0, Ethernet0, 00:00:19
  *                      via 10.0.2.0, Ethernet4, 00:00:19
C>*172.20.20.0/24 is directly connected, eth0, 00:00:26
```

## `show ip route 10.10.3.0/24`

exit code: 0

```
Routing entry for 10.10.3.0/24
  Known via "bgp", distance 20, metric 0, best
  Last update 00:00:19 ago
  * 10.0.1.0, via Ethernet0
  * 10.0.2.0, via Ethernet4
```

## `show ip bgp summary`

exit code: 0

```

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 vrf-id 0
BGP table version 8
RIB entries 15, using 1920 bytes of memory
Peers 2, using 48144 KiB of memory
Peer groups 0, using 0 bytes of memory


Neighbhor      V     AS    MsgRcvd    MsgSent    TblVer    InQ    OutQ  Up/Down      State/PfxRcd  NeighborName
-----------  ---  -----  ---------  ---------  --------  -----  ------  ---------  --------------  --------------
10.0.1.0       4  65100          6          6         8      0       0  00:00:20                4
10.0.2.0       4  65100          6          6         8      0       0  00:00:20                4

Total number of neighbors 2
```

## `show ip bgp neighbors`

exit code: 0

```
BGP neighbor is 10.0.1.0, remote AS 65100, local AS 65101, external link
  Local Role: undefined
  Remote Role: undefined
 Description: spine1
Hostname: spine1
  BGP version 4, remote router ID 10.255.0.1, local router ID 10.255.0.11
  BGP state = Established, up for 00:00:20
  Last read 00:00:19, Last write 00:00:19
  Hold time is 180 seconds, keepalive interval is 60 seconds
  Configured hold time is 180 seconds, keepalive interval is 60 seconds
  Configured tcp-mss is 0, synced tcp-mss is 9048
  Configured conditional advertisements interval is 60 seconds
  Neighbor capabilities:
    4 Byte AS: advertised and received
    Extended Message: advertised and received
    AddPath:
      IPv4 Unicast: RX advertised and received
    Paths-Limit:
      IPv4 Unicast: advertised (0) and received (0)
    Long-lived Graceful Restart: advertised and received
      Address families by peer:
    Route refresh: advertised and received
    Enhanced Route Refresh: advertised and received
    Address Family IPv4 Unicast: advertised and received
    Hostname Capability: advertised (name: leaf1,domain name: n/a) received (name: spine1,domain name: n/a)
```

## `vtysh -c 'show bgp summary'`

exit code: 0

```

IPv4 Unicast Summary:
BGP router identifier 10.255.0.11, local AS number 65101 VRF default vrf-id 0
BGP table version 8
RIB entries 15, using 1920 bytes of memory
Peers 2, using 47 KiB of memory

Neighbor        V         AS   MsgRcvd   MsgSent   TblVer  InQ OutQ  Up/Down State/PfxRcd   PfxSnt Desc
10.0.1.0        4      65100         6         6        8    0    0 00:00:20            4        8 spine1
10.0.2.0        4      65100         6         6        8    0    0 00:00:20            4        8 spine2

Total number of neighbors 2
```

## `vtysh -c 'show bgp ipv4 unicast'`

exit code: 0

```
BGP table version is 8, local router ID is 10.255.0.11, vrf id 0
Default local pref 100, local AS 65101
Status codes:  s suppressed, d damped, h history, u unsorted, * valid, > best, = multipath,
               i internal, r RIB-failure, S Stale, R Removed
Nexthop codes: @NNN nexthop's vrf id, < announce-nh-self
Origin codes:  i - IGP, e - EGP, ? - incomplete
RPKI validation codes: V valid, I invalid, N Not found

     Network          Next Hop            Metric LocPrf Weight Path
 *>  10.10.1.0/24     0.0.0.0                  0         32768 i
 *>  10.10.2.0/24     0.0.0.0                  0         32768 i
 *>  10.10.3.0/24     10.0.1.0                               0 65100 65102 i
 *=                   10.0.2.0                               0 65100 65102 i
 *>  10.10.4.0/24     10.0.1.0                               0 65100 65102 i
 *=                   10.0.2.0                               0 65100 65102 i
 *>  10.255.0.1/32    10.0.1.0                 0             0 65100 i
 *>  10.255.0.2/32    10.0.2.0                 0             0 65100 i
 *>  10.255.0.11/32   0.0.0.0                  0         32768 i
 *>  10.255.0.12/32   10.0.1.0                               0 65100 65102 i
 *=                   10.0.2.0                               0 65100 65102 i

Displayed 8 routes and 11 total paths
```

## `vtysh -c 'show bgp ipv4 unicast 10.10.3.0/24'`

exit code: 0

```
BGP routing table entry for 10.10.3.0/24, version 6
Paths: (2 available, best #1, table default)
  Advertised to peers:
  10.0.1.0 10.0.2.0
  65100 65102
    10.0.1.0 from 10.0.1.0 (10.255.0.1)
      Origin IGP, valid, external, multipath, best (Router ID)
      Last update: Sun Dec 20 02:58:37 2026
  65100 65102
    10.0.2.0 from 10.0.2.0 (10.255.0.2)
      Origin IGP, valid, external, multipath
      Last update: Sun Dec 20 02:58:37 2026
```

## `show ip bgp network 10.10.3.0/24`

exit code: 0

```
BGP routing table entry for 10.10.3.0/24, version 6
Paths: (2 available, best #1, table default)
  Advertised to peers:
  10.0.1.0 10.0.2.0
  65100 65102
    10.0.1.0 from 10.0.1.0 (10.255.0.1)
      Origin IGP, valid, external, multipath, best (Router ID)
      Last update: Sun Dec 20 02:58:37 2026
  65100 65102
    10.0.2.0 from 10.0.2.0 (10.255.0.2)
      Origin IGP, valid, external, multipath
      Last update: Sun Dec 20 02:58:37 2026
```

## `show ip bgp neighbors 10.0.1.0 advertised-routes`

exit code: 2

```
Usage: show ip bgp neighbors [OPTIONS] [IPADDRESS] [[routes|advertised-
                             routes|received-routes]]
Try 'show ip bgp neighbors -h' for help.

Error:  Bgp neighbor 10.0.1.0 not configured
```

## `show ip bgp neighbors 10.0.1.0 routes`

exit code: 2

```
Usage: show ip bgp neighbors [OPTIONS] [IPADDRESS] [[routes|advertised-
                             routes|received-routes]]
Try 'show ip bgp neighbors -h' for help.

Error:  Bgp neighbor 10.0.1.0 not configured
```

## `vtysh -c 'show bgp ipv4 unicast neighbors 10.0.1.0 advertised-routes'`

exit code: 0

```
BGP table version is 8, local router ID is 10.255.0.11, vrf id 0
Default local pref 100, local AS 65101
Status codes:  s suppressed, d damped, h history, u unsorted, * valid, > best, = multipath,
               i internal, r RIB-failure, S Stale, R Removed
Nexthop codes: @NNN nexthop's vrf id, < announce-nh-self
Origin codes:  i - IGP, e - EGP, ? - incomplete
RPKI validation codes: V valid, I invalid, N Not found

     Network          Next Hop            Metric LocPrf Weight Path
 *>  10.10.1.0/24     0.0.0.0                  0         32768 i
 *>  10.10.2.0/24     0.0.0.0                  0         32768 i
 *>  10.10.3.0/24     0.0.0.0                                0 65100 65102 i
 *>  10.10.4.0/24     0.0.0.0                                0 65100 65102 i
 *>  10.255.0.1/32    0.0.0.0                                0 65100 i
 *>  10.255.0.2/32    0.0.0.0                                0 65100 i
 *>  10.255.0.11/32   0.0.0.0                  0         32768 i
 *>  10.255.0.12/32   0.0.0.0                                0 65100 65102 i

Total number of prefixes 8, total number of paths 8
```

## `vtysh -c 'show bgp ipv4 unicast neighbors 10.0.1.0 routes'`

exit code: 0

```
BGP table version is 8, local router ID is 10.255.0.11, vrf id 0
Default local pref 100, local AS 65101
Status codes:  s suppressed, d damped, h history, u unsorted, * valid, > best, = multipath,
               i internal, r RIB-failure, S Stale, R Removed
Nexthop codes: @NNN nexthop's vrf id, < announce-nh-self
Origin codes:  i - IGP, e - EGP, ? - incomplete
RPKI validation codes: V valid, I invalid, N Not found

     Network          Next Hop            Metric LocPrf Weight Path
 *>  10.10.3.0/24     10.0.1.0                               0 65100 65102 i
 *>  10.10.4.0/24     10.0.1.0                               0 65100 65102 i
 *>  10.255.0.1/32    10.0.1.0                 0             0 65100 i
 *>  10.255.0.12/32   10.0.1.0                               0 65100 65102 i

Displayed 4 routes and 11 total paths
```

## `vtysh -c 'show bgp neighbors 10.0.1.0' | grep -E 'BGP state|remote AS|Last reset'`

exit code: 0

```
BGP neighbor is 10.0.1.0, remote AS 65100, local AS 65101, external link
  BGP state = Established, up for 00:00:21
  Last reset never
```

## `vtysh -c 'show ip route'`

exit code: 0

```
Codes: K - kernel route, C - connected, L - local, S - static,
       R - RIP, O - OSPF, I - IS-IS, B - BGP, E - EIGRP, N - NHRP,
       T - Table, v - VNC, V - VNC-Direct, A - Babel, F - PBR,
       f - OpenFabric, t - Table-Direct,
       > - selected route, * - FIB route, q - queued, r - rejected, b - backup
       t - trapped, o - offload failure

IPv4 unicast VRF default:
K>* 0.0.0.0/0 [0/0] via 172.20.20.1, eth0, weight 1, 00:00:27
C>* 10.0.1.0/31 is directly connected, Ethernet0, weight 1, 00:00:27
C>* 10.0.2.0/31 is directly connected, Ethernet4, weight 1, 00:00:27
C>* 10.10.1.0/24 is directly connected, Ethernet8, weight 1, 00:00:27
C>* 10.10.2.0/24 is directly connected, Ethernet12, weight 1, 00:00:27
B>* 10.10.3.0/24 [20/0] via 10.0.1.0, Ethernet0, weight 1, 00:00:20
  *                     via 10.0.2.0, Ethernet4, weight 1, 00:00:20
B>* 10.10.4.0/24 [20/0] via 10.0.1.0, Ethernet0, weight 1, 00:00:20
  *                     via 10.0.2.0, Ethernet4, weight 1, 00:00:20
B>* 10.255.0.1/32 [20/0] via 10.0.1.0, Ethernet0, weight 1, 00:00:20
B>* 10.255.0.2/32 [20/0] via 10.0.2.0, Ethernet4, weight 1, 00:00:20
C>* 10.255.0.11/32 is directly connected, Loopback0, weight 1, 00:00:27
B>* 10.255.0.12/32 [20/0] via 10.0.1.0, Ethernet0, weight 1, 00:00:20
  *                       via 10.0.2.0, Ethernet4, weight 1, 00:00:20
C>* 172.20.20.0/24 is directly connected, eth0, weight 1, 00:00:27
```

## `vtysh -c 'show ip route 10.10.3.0/24'`

exit code: 0

```
Routing entry for 10.10.3.0/24
  Known via "bgp", distance 20, metric 0, best
  Last update 00:00:20 ago
  * 10.0.1.0, via Ethernet0, weight 1
  * 10.0.2.0, via Ethernet4, weight 1
```

## `vtysh -c 'show running-config'`

exit code: 0

```
Building configuration...

Current configuration:
!
frr version 10.4.1
frr defaults traditional
hostname leaf1
zebra nexthop-group keep 1
fpm address 127.0.0.1
no fpm use-next-hop-groups
service integrated-vtysh-config
!
router bgp 65101
 bgp router-id 10.255.0.11
 no bgp ebgp-requires-policy
 neighbor 10.0.1.0 remote-as 65100
 neighbor 10.0.1.0 description spine1
 neighbor 10.0.2.0 remote-as 65100
 neighbor 10.0.2.0 description spine2
 !
 address-family ipv4 unicast
  network 10.10.1.0/24
  network 10.10.2.0/24
  network 10.255.0.11/32
  maximum-paths 8
```

## `vtysh -c 'show interface brief'`

exit code: 0

```
Interface       Status  VRF             Addresses
---------       ------  ---             ---------
Bridge          up      default         fe80::cbd:ccff:febf:8c5a/64
Ethernet0       up      default         10.0.1.1/31
                                        fe80::cbd:ccff:febf:8c5a/64
Ethernet4       up      default         10.0.2.1/31
                                        fe80::cbd:ccff:febf:8c5a/64
Ethernet8       up      default         10.10.1.1/24
                                        fe80::cbd:ccff:febf:8c5a/64
Ethernet12      up      default         10.10.2.1/24
                                        fe80::cbd:ccff:febf:8c5a/64
Ethernet16      down    default         
Ethernet20      down    default         
Ethernet24      down    default         
Ethernet28      down    default         
Ethernet32      down    default         
Ethernet36      down    default         
Ethernet40      down    default         
Ethernet44      down    default         
Ethernet48      down    default         
Ethernet52      down    default         
Ethernet56      down    default         
Ethernet60      down    default         
Ethernet64      down    default         
Ethernet68      down    default         
```

## `ip route show`

exit code: 0

```
default via 172.20.20.1 dev eth0 
10.0.1.0/31 dev Ethernet0 proto kernel scope link src 10.0.1.1 
10.0.2.0/31 dev Ethernet4 proto kernel scope link src 10.0.2.1 
10.10.1.0/24 dev Ethernet8 proto kernel scope link src 10.10.1.1 
10.10.2.0/24 dev Ethernet12 proto kernel scope link src 10.10.2.1 
10.10.3.0/24 nhid 40 proto bgp metric 20 
	nexthop via 10.0.1.0 dev Ethernet0 weight 1 
	nexthop via 10.0.2.0 dev Ethernet4 weight 1 
10.10.4.0/24 nhid 40 proto bgp metric 20 
	nexthop via 10.0.1.0 dev Ethernet0 weight 1 
	nexthop via 10.0.2.0 dev Ethernet4 weight 1 
10.255.0.1 nhid 35 via 10.0.1.0 dev Ethernet0 proto bgp metric 20 
10.255.0.2 nhid 36 via 10.0.2.0 dev Ethernet4 proto bgp metric 20 
10.255.0.12 nhid 40 proto bgp metric 20 
	nexthop via 10.0.1.0 dev Ethernet0 weight 1 
	nexthop via 10.0.2.0 dev Ethernet4 weight 1 
172.20.20.0/24 dev eth0 proto kernel scope link src 172.20.20.9 
```

## `ip route get 10.10.3.11`

exit code: 0

```
10.10.3.11 via 10.0.2.0 dev Ethernet4 src 10.0.2.1 uid 0 
    cache 
```

## `show queue counters Ethernet0`

exit code: 0

```
For namespace :
     Port    TxQ    Counter/pkts    Counter/bytes    Drop/pkts    Drop/bytes
---------  -----  --------------  ---------------  -----------  ------------
Ethernet0    UC0               0                0            0             0
Ethernet0    UC1               0                0            0             0
Ethernet0    UC2               0                0            0             0
Ethernet0    UC3               0                0            0             0
Ethernet0    UC4               0                0            0             0
Ethernet0    UC5               0                0            0             0
Ethernet0    UC6               0                0            0             0
Ethernet0    UC7               0                0            0             0
Ethernet0    UC8               0                0            0             0
Ethernet0    UC9               0                0            0             0
Ethernet0   MC10               0                0            0             0
Ethernet0   MC11               0                0            0             0
Ethernet0   MC12               0                0            0             0
Ethernet0   MC13               0                0            0             0
Ethernet0   MC14               0                0            0             0
Ethernet0   MC15               0                0            0             0
Ethernet0   MC16               0                0            0             0
Ethernet0   MC17               0                0            0             0
Ethernet0   MC18               0                0            0             0
Ethernet0   MC19               0                0            0             0
```

## `show pfc counters`

exit code: 0

```
    Port Rx    PFC0    PFC1    PFC2    PFC3    PFC4    PFC5    PFC6    PFC7
-----------  ------  ------  ------  ------  ------  ------  ------  ------
  Ethernet0       0       0       0       0       0       0       0       0
  Ethernet4       0       0       0       0       0       0       0       0
  Ethernet8       0       0       0       0       0       0       0       0
 Ethernet12       0       0       0       0       0       0       0       0
 Ethernet16       0       0       0       0       0       0       0       0
 Ethernet20       0       0       0       0       0       0       0       0
 Ethernet24       0       0       0       0       0       0       0       0
 Ethernet28       0       0       0       0       0       0       0       0
 Ethernet32       0       0       0       0       0       0       0       0
 Ethernet36       0       0       0       0       0       0       0       0
 Ethernet40       0       0       0       0       0       0       0       0
 Ethernet44       0       0       0       0       0       0       0       0
 Ethernet48       0       0       0       0       0       0       0       0
 Ethernet52       0       0       0       0       0       0       0       0
 Ethernet56       0       0       0       0       0       0       0       0
 Ethernet60       0       0       0       0       0       0       0       0
 Ethernet64       0       0       0       0       0       0       0       0
 Ethernet68       0       0       0       0       0       0       0       0
 Ethernet72       0       0       0       0       0       0       0       0
 Ethernet76       0       0       0       0       0       0       0       0
 Ethernet80       0       0       0       0       0       0       0       0
 Ethernet84       0       0       0       0       0       0       0       0
 Ethernet88       0       0       0       0       0       0       0       0
```

## `show pfc asymmetric`

exit code: 0

```

Interface    Asymmetric
-----------  ------------
Ethernet0    N/A
Ethernet4    N/A
Ethernet8    N/A
Ethernet12   N/A
Ethernet16   N/A
Ethernet20   N/A
Ethernet24   N/A
Ethernet28   N/A
Ethernet32   N/A
Ethernet36   N/A
Ethernet40   N/A
Ethernet44   N/A
Ethernet48   N/A
Ethernet52   N/A
Ethernet56   N/A
Ethernet60   N/A
Ethernet64   N/A
Ethernet68   N/A
Ethernet72   N/A
Ethernet76   N/A
Ethernet80   N/A
Ethernet84   N/A
```

## `show priority-group watermark headroom`

exit code: 0

```
Ingress headroom per PG:
       Port    PG0    PG1    PG2    PG3    PG4    PG5    PG6    PG7
-----------  -----  -----  -----  -----  -----  -----  -----  -----
  Ethernet0      0      0      0      0      0      0      0      0
  Ethernet4      0      0      0      0      0      0      0      0
  Ethernet8      0      0      0      0      0      0      0      0
 Ethernet12      0      0      0      0      0      0      0      0
 Ethernet16      0      0      0      0      0      0      0      0
 Ethernet20      0      0      0      0      0      0      0      0
 Ethernet24      0      0      0      0      0      0      0      0
 Ethernet28      0      0      0      0      0      0      0      0
 Ethernet32      0      0      0      0      0      0      0      0
 Ethernet36      0      0      0      0      0      0      0      0
 Ethernet40      0      0      0      0      0      0      0      0
 Ethernet44      0      0      0      0      0      0      0      0
 Ethernet48      0      0      0      0      0      0      0      0
 Ethernet52      0      0      0      0      0      0      0      0
 Ethernet56      0      0      0      0      0      0      0      0
 Ethernet60      0      0      0      0      0      0      0      0
 Ethernet64      0      0      0      0      0      0      0      0
 Ethernet68      0      0      0      0      0      0      0      0
 Ethernet72      0      0      0      0      0      0      0      0
 Ethernet76      0      0      0      0      0      0      0      0
 Ethernet80      0      0      0      0      0      0      0      0
 Ethernet84      0      0      0      0      0      0      0      0
```

## `show buffer_pool`

exit code: 0

```
Usage: show buffer_pool [OPTIONS] COMMAND [ARGS]...

  Show details of the buffer pools

Options:
  -?, -h, --help  Show this message and exit.

Commands:
  persistent-watermark  Show persistent WM for buffer pools
  watermark             Show user WM for buffer pools
```

## `show buffer information`

exit code: 0

```
No buffer pool information available
No buffer profile information available
```

## `show ecn`

exit code: 0

```
Profile: AZURE_LOSSLESS
-----------------------  -------
ecn                      ecn_all
green_drop_probability   5
green_max_threshold      2097152
green_min_threshold      1048576
red_drop_probability     5
red_max_threshold        2097152
red_min_threshold        1048576
wred_green_enable        true
wred_red_enable          true
wred_yellow_enable       true
yellow_drop_probability  5
yellow_max_threshold     2097152
yellow_min_threshold     1048576
-----------------------  -------
```

## `show qos interface Ethernet0`

exit code: 2

```
Usage: show [OPTIONS] COMMAND [ARGS]...
Try 'show -h' for help.

Error: No such command 'qos'.
```

## `show mmu`

exit code: 0

```
Pool: egress_lossless_pool
----  --------
mode  static
size  12766208
type  egress
----  --------

Pool: egress_lossy_pool
----  -------
mode  dynamic
size  7326924
type  egress
----  -------

Pool: ingress_lossless_pool
----  --------
mode  dynamic
size  12766208
type  ingress
----  --------

Profile: egress_lossless_profile
---------  --------------------
pool       egress_lossless_pool
size       0
```

## `show watermark telemetry interval`

exit code: 0

```

Telemetry interval 120 second(s)
```

## `show interfaces pfc asymmetric`

exit code: 2

```
Usage: show interfaces [OPTIONS] COMMAND [ARGS]...
Try 'show interfaces -h' for help.

Error: No such command 'pfc'.
```

## `show acl table`

exit code: 0

```
Name    Type    Binding    Description    Stage    Status
------  ------  ---------  -------------  -------  --------
```

## `show acl rule`

exit code: 0

```
Table    Rule    Priority    Action    Match    Status
-------  ------  ----------  --------  -------  --------
```

## `ping -c 2 10.0.1.0`

exit code: 0

```
PING 10.0.1.0 (10.0.1.0) 56(84) bytes of data.
64 bytes from 10.0.1.0: icmp_seq=1 ttl=64 time=0.228 ms
64 bytes from 10.0.1.0: icmp_seq=2 ttl=64 time=0.618 ms

--- 10.0.1.0 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1030ms
rtt min/avg/max/mdev = 0.228/0.423/0.618/0.195 ms
```

## `timeout 5 tcpdump -c 3 -ni Ethernet0`

exit code: 124

```
tcpdump: verbose output suppressed, use -v[v]... for full protocol decode
listening on Ethernet0, link-type EN10MB (Ethernet), snapshot length 262144 bytes

0 packets captured
2 packets received by filter
0 packets dropped by kernel
```

## `ethtool Ethernet0 | head -8`

exit code: 0

```
Settings for Ethernet0:
	Supported ports: [  ]
	Supported link modes:   Not reported
	Supported pause frame use: No
	Supports auto-negotiation: No
	Supported FEC modes: Not reported
	Advertised link modes:  Not reported
	Advertised pause frame use: No
```

## `sonic-db-cli APPL_DB keys 'ROUTE_TABLE:10.10.3*'`

exit code: 0

```
ROUTE_TABLE:10.10.3.0/24
```

## `sonic-db-cli ASIC_DB keys '*ROUTE_ENTRY*' | grep 10.10.3`

exit code: 0

```
ASIC_STATE:SAI_OBJECT_TYPE_ROUTE_ENTRY:{"dest":"10.10.3.0/24","switch_id":"oid:0x21000000000000","vr":"oid:0x3000000000006"}
```

## `which tcpdump traceroute iperf3 ethtool mtr`

exit code: 1

```
/usr/bin/tcpdump
/usr/sbin/ethtool
```

## `show techsupport --help | head -5`

exit code: 0

```
Usage: show techsupport [OPTIONS]

  Gather information for troubleshooting

Options:
```

