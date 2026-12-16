#!/bin/sh
# gpu4: one link to its leaf. eth0 stays the lab's management network.
ip addr add 10.10.4.11/24 dev eth1
ip link set eth1 up
ip link set eth1 mtu 9000
ip route add 10.0.0.0/8 via 10.10.4.1
