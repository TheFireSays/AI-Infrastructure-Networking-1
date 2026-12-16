# Lab 05: A lossless class for RoCE (DSCP, PFC, ECN, watchdog)

**Time:** about 50 minutes. **Starts from:** the finished fabric (`make up`).

## What

RDMA over Converged Ethernet (RoCE v2) is how GPUs in most Ethernet AI fabrics
read and write each other's memory. You'll give RoCE its own lossless class
on leaf1, the way it's done on a real SONiC switch:

- **Classify:** traffic marked DSCP 26 goes in traffic class 3. Congestion
  notifications (CNPs), marked DSCP 48, go in a higher class.
- **PFC (priority flow control):** when class 3's buffer on a port fills,
  the switch sends a pause frame for priority 3 only, and the sender upstream
  stops just that class for a moment. Nothing in class 3 is dropped.
- **ECN (explicit congestion notification):** before the buffer is full, the
  switch marks packets instead of dropping them. The receiving NIC sends a
  CNP back, and the sending NIC slows down (that loop is called DCQCN).
- **PFC watchdog:** if a queue stays paused too long, the switch stops
  honoring the pauses on it, so one stuck NIC can't freeze the fabric.

## Why

RoCE NICs recover from a lost packet slowly, by resending a large chunk of
data, so a few drops can cut a training job's throughput sharply. PFC stops
the drops, but pausing is blunt: a pause can spread back through the fabric
and slow flows that had nothing to do with the congestion. ECN is the gentle
first line, so that PFC only has to act in short bursts. The watchdog is the
safety net for when pauses go wrong.

**What this switch can and can't show you.** This SONiC switch is software:
the Linux kernel forwards the packets, and there's no chip with buffers and
queues underneath. So everything you configure here is checked all the way
down to the ASIC database, the last stop before the chip, but queue, PFC and
buffer counters stay at 0, because nothing fills a buffer. The commands are
the ones you'd use on a hardware switch. Course 2 covers how the class behaves
under load.

## How

All commands run in a shell on leaf1 unless the block says otherwise
(`docker exec -it clab-fabric-leaf1 bash`).

### Part 1: What's there now

<!-- on: leaf1 shell -->
```
sonic-db-cli CONFIG_DB hgetall 'PORT_QOS_MAP|Ethernet0'
pfc show priority Ethernet0
```

`sonic-db-cli` reads SONiC's configuration database (CONFIG_DB), where every
setting you make with `config` lands. `PORT_QOS_MAP|Ethernet0` holds which
QoS maps and which PFC priorities port Ethernet0 uses. It's empty `{}`, and
`pfc show` can't find the port, because no QoS has been applied to any port
yet. The maps themselves exist, waiting to be used:

<!-- on: leaf1 shell -->
```
sonic-db-cli CONFIG_DB hgetall 'DSCP_TO_TC_MAP|AZURE'
```

Each pair is DSCP value to traffic class. Find `'26'`. Which class does it go
to now? And `'48'`?

### Part 2: Apply the platform's QoS

Every SONiC hardware platform ships a QoS and buffer template. This command
applies it to every port:

<!-- on: leaf1 shell -->
```
config qos reload --no-dynamic-buffer
sleep 10
sonic-db-cli CONFIG_DB hgetall 'PORT_QOS_MAP|Ethernet0'
sonic-db-cli CONFIG_DB hgetall 'QUEUE|Ethernet0|3'
pfc show priority Ethernet0
vtysh -c 'show bgp summary' | tail -4
```

Read what Ethernet0 now has:

- `dscp_to_tc_map`, `tc_to_queue_map`, `tc_to_pg_map`: the chain from DSCP
  to traffic class, then to an egress queue and an ingress priority group
  (where PFC counts buffer use).
- `pfc_enable: 3,4`: priorities 3 and 4 are lossless.
- `pfcwd_sw_enable: 3,4`: the watchdog may guard those two.
- Queue 3 has `wred_profile: AZURE_LOSSLESS`: that's where the ECN
  thresholds live.

BGP stayed up: reloading QoS doesn't touch routing.

### Part 3: Put RoCE in class 3

Predict: after the reload, which class does DSCP 26 go to?

<!-- on: leaf1 shell -->
```
sonic-db-cli CONFIG_DB hget 'DSCP_TO_TC_MAP|AZURE' 26
sonic-db-cli CONFIG_DB hget 'DSCP_TO_TC_MAP|AZURE' 48
```

DSCP 26 is in class 1, a lossy class. RoCE traffic marked 26 would get no PFC
protection at all. That mismatch, where the NICs mark one value and the
switches expect another, is one of the most common RoCE mistakes. DSCP 48 is
in class 6, a separate class, which is what you want for CNPs: they must get
through quickly even when class 3 is congested.

SONiC's usual way to change configuration is a small file in CONFIG_DB's own
layout, loaded with `config load`. It merges into what's there:

<!-- on: leaf1 shell -->
```
echo '{"DSCP_TO_TC_MAP": {"AZURE": {"26": "3"}}}' > /tmp/roce-qos.json
config load /tmp/roce-qos.json -y
sonic-db-cli CONFIG_DB hget 'DSCP_TO_TC_MAP|AZURE' 26
```

Now follow the change down to the chip. SONiC's orchestration agent
(orchagent) picks up the change and programs the chip through another
database, ASIC_DB:

<!-- on: leaf1 shell -->
```
sleep 3
for k in $(sonic-db-cli ASIC_DB keys '*SAI_OBJECT_TYPE_QOS_MAP*'); do sonic-db-cli ASIC_DB hget "$k" SAI_QOS_MAP_ATTR_MAP_TO_VALUE_LIST; done | grep -o '"dscp":26[^}]*}[^}]*}'
```

The second command is a search you can copy as it is: it looks through every
QoS map in ASIC_DB for the DSCP 26 entry. Read the end of its output:
`"tc":3`. When a setting doesn't seem to work on a hardware switch, this is
the trail you follow: is it in CONFIG_DB, and did it reach ASIC_DB? If it's
in the first and not the second, orchagent rejected it, and the reason is in
the switch log (`/var/log/syslog`).

### Part 4: PFC on priority 3 only

You have one lossless class, so make only priority 3 lossless. Every extra
lossless priority reserves buffer headroom on every port, and buffer is the
scarcest thing a switch has.

<!-- on: leaf1 shell -->
```
config interface pfc priority Ethernet0 4 off
config interface pfc priority Ethernet4 4 off
config interface pfc priority Ethernet8 4 off
config interface pfc priority Ethernet12 4 off
pfc show priority Ethernet0
```

Look at it in ASIC_DB. This counts the PFC setting across all of the
switch's ports:

<!-- on: leaf1 shell -->
```
sleep 3
for k in $(sonic-db-cli ASIC_DB keys 'ASIC_STATE:SAI_OBJECT_TYPE_PORT:*'); do sonic-db-cli ASIC_DB hget "$k" SAI_PORT_ATTR_PRIORITY_FLOW_CONTROL; done | grep . | sort | uniq -c
```

The chip takes PFC as a bitmask, one bit per priority. `24` is binary
`00011000`: bits 3 and 4, so priorities 3 and 4. `8` is `00001000`: priority 3
alone. Your four ports show 8; the 28 ports you didn't touch still show 24.

### Part 5: ECN thresholds

<!-- on: leaf1 shell -->
```
ecnconfig -l
```

The profile marks packets with ECN (`ecn_all`) between a minimum and a
maximum queue depth, in bytes. Below `green_min_threshold` nothing is marked;
between min and max, the chance of marking grows up to
`green_drop_probability` percent; above max, everything is marked. The
default starts marking at 1 MB, which is late: by then PFC may already be
pausing. Start marking earlier:

<!-- on: leaf1 shell -->
```
config ecn -profile AZURE_LOSSLESS -gmin 150000 -gmax 1500000 -gdrop 5
ecnconfig -l
sleep 3
k=$(sonic-db-cli ASIC_DB keys '*SAI_OBJECT_TYPE_WRED*' | head -1); sonic-db-cli ASIC_DB hget "$k" SAI_WRED_ATTR_GREEN_MIN_THRESHOLD
```

The last line reads the new minimum from the chip's WRED object (WRED is the
mechanism that does ECN marking). These values are a teaching choice; Course 2
works out how to size them for a link speed.

### Part 6: PFC watchdog

<!-- on: leaf1 shell -->
```
config pfcwd start --action drop Ethernet0 Ethernet4 Ethernet8 Ethernet12 200 --restoration-time 200
show pfcwd config
```

If a lossless queue stays paused for 200 ms, the watchdog declares a storm,
drops that queue's traffic instead of holding it, and lets go after 200 ms
without pauses. Dropping sounds wrong for a lossless class, but a queue
that never drains is worse: its pauses spread upstream and can lock up a
whole fabric.

### Part 7: Mark traffic and watch the mark cross the fabric

The DSCP value lives in the top 6 bits of the IP header's TOS byte, so DSCP 26
is a TOS of 26 × 4 = 104, written `0x68`. On gpu1, capture in the background
and ping gpu3 with that mark:

<!-- on: gpu1 shell -->
```
timeout 5 tcpdump -n -v -c 2 -i eth1 icmp & sleep 1; ping -c 1 -Q 0x68 10.10.3.11; wait
```

`&` runs the capture in the background so the ping can run beside it. The
first packet is your request leaving gpu1 (`tos 0x68, ttl 64`). The second is
gpu3's reply arriving (`tos 0x68, ttl 61`): it crossed leaf2, a spine and
leaf1, and every switch kept the mark. A switch that rewrote or cleared DSCP
would put RoCE in the wrong class on every hop after it.

On a hardware switch you'd now see that traffic counted in queue 3:

<!-- on: leaf1 shell -->
```
show queue counters Ethernet0
```

Here every counter is 0, for the reason in the box above.

### Part 8: Save

<!-- on: leaf1 shell -->
```
config save -y
grep -c '"26": "3"' /etc/sonic/config_db.json
```

`config save` writes CONFIG_DB to `/etc/sonic/config_db.json`, which the
switch reads when it boots. Until you save, a reboot loses everything you did.

### Start over

`make reset` rebuilds the fabric with no QoS applied to the ports.

## Check yourself

1. The NICs mark RoCE with DSCP 24, but the switches put DSCP 26 in the
   lossless class. What happens to RoCE under congestion?
2. Why does the CNP class (DSCP 48) have to be separate from the RoCE class?
3. A port's PFC bitmask in ASIC_DB reads `40`. Which priorities are lossless?
4. Why mark with ECN well before the PFC threshold, instead of relying on PFC?

Answers:

1. It lands in a lossy class, so it gets no PFC: packets are dropped when the
   queue fills, the NICs resend, and throughput falls, with nothing on the
   switch saying why. Check that NIC and switch agree on DSCP first.
2. A CNP tells a sender to slow down. If it waited behind the congested RoCE
   traffic, or was paused with it, the signal would arrive too late to help.
3. 40 is binary `00101000`: priorities 3 and 5.
4. ECN slows only the senders causing the congestion. A PFC pause stops
   everything in that class on the link, including innocent flows, and the
   pause can spread upstream. ECN first keeps PFC to short bursts.

Answer to Part 1: DSCP 26 goes to class 1 and DSCP 48 to class 6.
