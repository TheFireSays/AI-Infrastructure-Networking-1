# Shared names for the lab scripts: the GPU hosts, their addresses, and the
# switch ports that face each one. Read by the other scripts with "source".
LAB="clab-fabric"
HOSTS=(gpu1 gpu2 gpu3 gpu4)
declare -A IP=([gpu1]=10.10.1.11 [gpu2]=10.10.2.11 [gpu3]=10.10.3.11 [gpu4]=10.10.4.11)
# Every link in the fabric as "nodeA:ifA nodeB:ifB", named nodeA-nodeB.
declare -A LINKS=(
  [spine1-leaf1]="spine1:eth1 leaf1:eth1"
  [spine1-leaf2]="spine1:eth2 leaf2:eth1"
  [spine2-leaf1]="spine2:eth1 leaf1:eth2"
  [spine2-leaf2]="spine2:eth2 leaf2:eth2"
  [leaf1-gpu1]="leaf1:eth3 gpu1:eth1"
  [leaf1-gpu2]="leaf1:eth4 gpu2:eth1"
  [leaf2-gpu3]="leaf2:eth3 gpu3:eth1"
  [leaf2-gpu4]="leaf2:eth4 gpu4:eth1"
)
LINKS_ORDER=(spine1-leaf1 spine1-leaf2 spine2-leaf1 spine2-leaf2 leaf1-gpu1 leaf1-gpu2 leaf2-gpu3 leaf2-gpu4)
# What each switch port connects to, for counter tables.
declare -A PEER=(
  [leaf1:Ethernet0]=spine1 [leaf1:Ethernet4]=spine2 [leaf1:Ethernet8]=gpu1 [leaf1:Ethernet12]=gpu2
  [leaf2:Ethernet0]=spine1 [leaf2:Ethernet4]=spine2 [leaf2:Ethernet8]=gpu3 [leaf2:Ethernet12]=gpu4
  [spine1:Ethernet0]=leaf1 [spine1:Ethernet4]=leaf2
  [spine2:Ethernet0]=leaf1 [spine2:Ethernet4]=leaf2
)
SWITCHES=(spine1 spine2 leaf1 leaf2)
SUDO=; [ "$(id -u)" = 0 ] || SUDO=sudo

need_fabric() {
  docker inspect "$LAB-gpu1" >/dev/null 2>&1 || { echo "The fabric isn't running. Run 'make up' first."; exit 1; }
}

# Size like 50M, 1G or 500K, in bytes (decimal: 1M = 1,000,000).
to_bytes() {
  local v=${1^^} n
  n=${v%[KMG]}
  case $v in
    *K) echo $(( n * 1000 )) ;;
    *M) echo $(( n * 1000000 )) ;;
    *G) echo $(( n * 1000000000 )) ;;
    *) echo "$v" ;;
  esac
}

# Start the traffic receivers on every host, one per possible sender, if they
# aren't running already. Sender gpuK always uses port 530K.
receivers_up() {
  local h k
  for h in "${HOSTS[@]}"; do
    for k in 1 2 3 4; do
      docker exec "$LAB-$h" iperf3 -s -D -p "530$k" >/dev/null 2>&1   # fails quietly if already running
    done
  done
  sleep 1
}

# Send bytes from one host to another in the background; results go to a file
# on the sender. Usage: send_bg FROM TO BYTES TAG
send_bg() {
  local k=${1#gpu}
  docker exec -d "$LAB-$1" sh -c "iperf3 -c ${IP[$2]} -p 530$k -n $3 -f m > /tmp/flow-$4-$2.txt 2>&1"
}

# Read a finished flow's result: prints "seconds Mbit/s retransmits", or "fail".
flow_result() {
  docker exec "$LAB-$1" sh -c "cat /tmp/flow-$3-$2.txt 2>/dev/null" |
    awk '/sender$/ { for (i = 1; i <= NF; i++) { if ($i ~ /^[0-9.]+-[0-9.]+$/) { split($i, t, "-"); s = t[2] }
                                                 if ($i == "Mbits/sec") { r = $(i-1); x = ($(i+1) ~ /^[0-9]+$/) ? $(i+1) : 0 } }
                     print s, r, x; found = 1 }
         END { if (!found) print "fail" }'
}

# Wait until no iperf3 client is left running on the given hosts.
wait_flows() {
  local h busy
  for _ in $(seq 1 1200); do
    busy=0
    for h in "$@"; do
      docker exec "$LAB-$h" sh -c 'pgrep -f "iperf3 -c" >/dev/null' && busy=1
    done
    [ $busy = 0 ] && return 0
    sleep 0.2
  done
  echo "Some flows were still running after 4 minutes; stopping them."
  for h in "$@"; do docker exec "$LAB-$h" pkill -f "iperf3 -c" 2>/dev/null; done
}

# Read the queue drops that netem counted on a switch port's Linux side.
# Usage: qdisc_drops NODE IF   (prints a number, 0 when there is no netem)
qdisc_drops() {
  docker exec "$LAB-$1" tc -s qdisc show dev "$2" 2>/dev/null |
    awk '/dropped/ { gsub(",", ""); for (i = 1; i <= NF; i++) if ($i == "(dropped") d += $(i+1) } END { print d + 0 }'
}

# The Linux interface behind a SONiC port: Ethernet0 is eth1, Ethernet4 eth2...
eth_of() { local n=${1#Ethernet}; echo "eth$(( n / 4 + 1 ))"; }
