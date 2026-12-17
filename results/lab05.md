# Lab 05 test

Every tagged command from the README, in order.

### 1. on leaf1 (shell, exit 0)

```
sonic-db-cli CONFIG_DB hgetall 'PORT_QOS_MAP|Ethernet0'
```

```
{}
```

### 2. on leaf1 (shell, exit 0)

```
pfc show priority Ethernet0
```

```
Cannot find interface Ethernet0
```

### 3. on leaf1 (shell, exit 0)

```
sonic-db-cli CONFIG_DB hgetall 'DSCP_TO_TC_MAP|AZURE'
```

```
{'0': '1', '1': '1', '10': '1', '11': '1', '12': '1', '13': '1', '14': '1', '15': '1', '16': '1', '17': '1', '18': '1', '19': '1', '2': '1', '20': '1', '21': '1', '22': '1', '23': '1', '24': '1', '25': '1', '26': '1', '27': '1', '28': '1', '29': '1', '3': '3', '30': '1', '31': '1', '32': '1', '33': '1', '34': '1', '35': '1', '36': '1', '37': '1', '38': '1', '39': '1', '4': '4', '40': '1', '41': '1', '42': '1', '43': '1', '44': '1', '45': '1', '46': '5', '47': '1', '48': '6', '49': '1', '5': '2', '50': '1', '51': '1', '52': '1', '53': '1', '54': '1', '55': '1', '56': '1', '57': '1', '58': '1', '59': '1', '6': '1', '60': '1', '61': '1', '62': '1', '63': '1', '7': '1', '8': '0', '9': '1'}
```

### 4. on leaf1 (shell, exit 0)

```
config qos reload --no-dynamic-buffer
```

```
Running command: /usr/local/bin/sonic-cfggen -d -t /usr/share/sonic/platform/Force10-S6000/buffers.json.j2,/tmp/cfg_buffer.json -t /usr/share/sonic/platform/Force10-S6000/qos.json.j2,/tmp/cfg_qos.json -y /etc/sonic/sonic_version.yml
Running command: /usr/local/bin/sonic-cfggen -j /tmp/cfg_buffer.json -j /tmp/cfg_qos.json --write-to-db
```

### 5. on leaf1 (shell, exit 0)

```
sleep 10
```

```

```

### 6. on leaf1 (shell, exit 0)

```
sonic-db-cli CONFIG_DB hgetall 'PORT_QOS_MAP|Ethernet0'
```

```
{'dscp_to_tc_map': 'AZURE', 'pfc_enable': '3,4', 'pfc_to_queue_map': 'AZURE', 'pfcwd_sw_enable': '3,4', 'tc_to_pg_map': 'AZURE', 'tc_to_queue_map': 'AZURE'}
```

### 7. on leaf1 (shell, exit 0)

```
sonic-db-cli CONFIG_DB hgetall 'QUEUE|Ethernet0|3'
```

```
{'scheduler': 'scheduler.1', 'wred_profile': 'AZURE_LOSSLESS'}
```

### 8. on leaf1 (shell, exit 0)

```
pfc show priority Ethernet0
```

```

Interface    Lossless priorities
-----------  ---------------------
Ethernet0    3,4
```

### 9. on leaf1 (shell, exit 0)

```
vtysh -c 'show bgp summary' | tail -4
```

```
10.0.1.0        4      65100         6         6        8    0    0 00:00:22            4        8 spine1
10.0.2.0        4      65100         6         6        8    0    0 00:00:22            4        8 spine2

Total number of neighbors 2
```

### 10. on leaf1 (shell, exit 0)

```
sonic-db-cli CONFIG_DB hget 'DSCP_TO_TC_MAP|AZURE' 26
```

```
1
```

### 11. on leaf1 (shell, exit 0)

```
sonic-db-cli CONFIG_DB hget 'DSCP_TO_TC_MAP|AZURE' 48
```

```
6
```

### 12. on leaf1 (shell, exit 0)

```
echo '{"DSCP_TO_TC_MAP": {"AZURE": {"26": "3"}}}' > /tmp/roce-qos.json
```

```

```

### 13. on leaf1 (shell, exit 0)

```
config load /tmp/roce-qos.json -y
```

```
Running command: /usr/local/bin/sonic-cfggen -j /tmp/roce-qos.json --write-to-db
```

### 14. on leaf1 (shell, exit 0)

```
sonic-db-cli CONFIG_DB hget 'DSCP_TO_TC_MAP|AZURE' 26
```

```
3
```

### 15. on leaf1 (shell, exit 0)

```
sleep 3
```

```

```

### 16. on leaf1 (shell, exit 0)

```
for k in $(sonic-db-cli ASIC_DB keys '*SAI_OBJECT_TYPE_QOS_MAP*'); do sonic-db-cli ASIC_DB hget "$k" SAI_QOS_MAP_ATTR_MAP_TO_VALUE_LIST; done | grep -o '"dscp":26[^}]*}[^}]*}'
```

```
"dscp":26,"fc":0,"mpls_exp":0,"pg":0,"prio":0,"qidx":0,"tc":0},"value":{"color":"SAI_PACKET_COLOR_GREEN","dot1p":0,"dscp":0,"fc":0,"mpls_exp":0,"pg":0,"prio":0,"qidx":0,"tc":3}
```

### 17. on leaf1 (shell, exit 0)

```
config interface pfc priority Ethernet0 4 off
```

```

```

### 18. on leaf1 (shell, exit 0)

```
config interface pfc priority Ethernet4 4 off
```

```

```

### 19. on leaf1 (shell, exit 0)

```
config interface pfc priority Ethernet8 4 off
```

```

```

### 20. on leaf1 (shell, exit 0)

```
config interface pfc priority Ethernet12 4 off
```

```

```

### 21. on leaf1 (shell, exit 0)

```
pfc show priority Ethernet0
```

```

Interface      Lossless priorities
-----------  ---------------------
Ethernet0                        3
```

### 22. on leaf1 (shell, exit 0)

```
sleep 3
```

```

```

### 23. on leaf1 (shell, exit 0)

```
for k in $(sonic-db-cli ASIC_DB keys 'ASIC_STATE:SAI_OBJECT_TYPE_PORT:*'); do sonic-db-cli ASIC_DB hget "$k" SAI_PORT_ATTR_PRIORITY_FLOW_CONTROL; done | grep . | sort | uniq -c
```

```
     28 24
      4 8
```

### 24. on leaf1 (shell, exit 0)

```
ecnconfig -l
```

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

### 25. on leaf1 (shell, exit 0)

```
config ecn -profile AZURE_LOSSLESS -gmin 150000 -gmax 1500000 -gdrop 5
```

```

```

### 26. on leaf1 (shell, exit 0)

```
ecnconfig -l
```

```
Profile: AZURE_LOSSLESS
-----------------------  -------
ecn                      ecn_all
green_drop_probability   5
green_max_threshold      1500000
green_min_threshold      150000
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

### 27. on leaf1 (shell, exit 0)

```
sleep 3
```

```

```

### 28. on leaf1 (shell, exit 0)

```
k=$(sonic-db-cli ASIC_DB keys '*SAI_OBJECT_TYPE_WRED*' | head -1); sonic-db-cli ASIC_DB hget "$k" SAI_WRED_ATTR_GREEN_MIN_THRESHOLD
```

```
150000
```

### 29. on leaf1 (shell, exit 0)

```
config pfcwd start --action drop Ethernet0 Ethernet4 Ethernet8 Ethernet12 200 --restoration-time 200
```

```

```

### 30. on leaf1 (shell, exit 0)

```
show pfcwd config
```

```
      PORT    ACTION    DETECTION TIME    RESTORATION TIME    HISTORY
----------  --------  ----------------  ------------------  ---------
 Ethernet0      drop               200                 200    disable
 Ethernet4      drop               200                 200    disable
 Ethernet8      drop               200                 200    disable
Ethernet12      drop               200                 200    disable
```

### 31. on gpu1 (shell, exit 0)

```
timeout 5 tcpdump -n -v -c 2 -i eth1 icmp & sleep 1; ping -c 1 -Q 0x68 10.10.3.11; wait
```

```
tcpdump: listening on eth1, link-type EN10MB (Ethernet), capture size 262144 bytes
PING 10.10.3.11 (10.10.3.11) 56(84) bytes of data.
64 bytes from 10.10.3.11: icmp_seq=1 ttl=61 time=0.739 ms

--- 10.10.3.11 ping statistics ---
1 packets transmitted, 1 received, 0% packet loss, time 0ms
rtt min/avg/max/mdev = 0.739/0.739/0.739/0.000 ms
02:21:09.289262 IP (tos 0x68, ttl 64, id 39839, offset 0, flags [DF], proto ICMP (1), length 84)
    10.10.1.11 > 10.10.3.11: ICMP echo request, id 41284, seq 1, length 64
02:21:09.289962 IP (tos 0x68, ttl 61, id 30417, offset 0, flags [none], proto ICMP (1), length 84)
    10.10.3.11 > 10.10.1.11: ICMP echo reply, id 41284, seq 1, length 64
2 packets captured
2 packets received by filter
0 packets dropped by kernel
```

### 32. on leaf1 (shell, exit 0)

```
show queue counters Ethernet0
```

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

### 33. on leaf1 (shell, exit 0)

```
config save -y
```

```
Running command: /usr/local/bin/sonic-cfggen -d --print-data > /etc/sonic/config_db.json
```

### 34. on leaf1 (shell, exit 0)

```
grep -c '"26": "3"' /etc/sonic/config_db.json
```

```
1
```

## Promises

- PASS: fresh fabric: no QoS on Ethernet0
- PASS: fresh fabric: pfc show can't find the port
- PASS: default map puts DSCP 26 in class 1
- PASS: after reload: PFC on 3,4
- PASS: after reload: DSCP map on the port
- PASS: queue 3 has the WRED/ECN profile
- PASS: pfc show lists 3,4
- PASS: BGP still up after the reload
- PASS: DSCP 26 in class 1 before the change
- PASS: DSCP 48 in class 6
- PASS: DSCP 26 in class 3 after config load
- PASS: ASIC_DB has DSCP 26 to class 3
- PASS: pfc show lists only 3
- PASS: ASIC_DB: four ports with bitmask 8
- PASS: ASIC_DB: 28 ports still with bitmask 24
- PASS: default ECN minimum is 1 MB
- PASS: new ECN minimum in CONFIG_DB
- PASS: new ECN minimum in ASIC_DB
- PASS: watchdog on Ethernet0, 200 ms
- PASS: watchdog on all four ports
- PASS: request leaves gpu1 with TOS 0x68
- PASS: reply crosses the fabric with TOS 0x68
- PASS: queue counters stay 0 on the virtual switch
- PASS: saved config has DSCP 26 to class 3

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

Lab 05 behaved as written.
