#!/usr/bin/env bash
# Rebuilds the fabric from the configuration that make save stored in saved/.
# Use it after the codespace stopped or after make down. It replaces whatever
# fabric is running now. It puts back the switch configs, the ECMP hash setting,
# the VXLAN device MTUs, the addresses added to the GPU hosts, and the link
# speeds, loss, delays and queues set with make links.
# Usage: make restore
here="$(cd "$(dirname "$0")" && pwd)"
source "$here/hosts.sh"
saved="$here/../saved"
topo="$here/../fabric/fabric.clab.yml"
for sw in "${SWITCHES[@]}"; do
  if [ ! -s "$saved/$sw/config_db.json" ]; then
    echo "There's no saved fabric to restore. Run make save while your fabric is running first."
    exit 1
  fi
done

echo "Building the fabric with empty switches..."
echo blank > "$here/../fabric/configs/lab-mode"
bash "$here/get-sonic.sh" || exit 1
$SUDO containerlab deploy -t "$topo" --reconfigure >/dev/null || {
  echo "containerlab couldn't build the fabric. Run make down, then make restore again."; exit 1; }

fail=0
for sw in "${SWITCHES[@]}"; do
  c="$LAB-$sw"
  docker cp "$saved/$sw/config_db.json" "$c:/tmp/saved_config_db.json" >/dev/null &&
    docker exec "$c" config load -y /tmp/saved_config_db.json >/dev/null 2>&1 || {
      echo "Couldn't load $sw's SONiC config."; fail=1; }
  if [ -e "$saved/$sw/bfdd-running" ] && ! docker exec "$c" pgrep -x bfdd >/dev/null 2>&1; then
    docker exec "$c" /usr/lib/frr/bfdd -A 127.0.0.1 -d >/dev/null 2>&1
    sleep 2
  fi
  docker cp "$saved/$sw/frr.conf" "$c:/tmp/saved_frr.conf" >/dev/null &&
    docker exec "$c" vtysh -f /tmp/saved_frr.conf >/dev/null 2>&1
  docker exec "$c" vtysh -c 'write memory' >/dev/null 2>&1
  docker exec "$c" config save -y >/dev/null 2>&1
  if [ -s "$saved/$sw/hash-policy" ]; then
    docker exec "$c" sysctl -qw net.ipv4.fib_multipath_hash_policy="$(cat "$saved/$sw/hash-policy")" >/dev/null 2>&1 ||
      { echo "Couldn't set $sw's ECMP hash setting."; fail=1; }
  fi
  if [ -s "$saved/$sw/vxlan-mtu" ]; then
    # SONiC builds the VXLAN device from the loaded config a few seconds later.
    while read -r dev mtu; do
      [ -n "$dev" ] || continue
      for _ in $(seq 1 30); do
        docker exec "$c" ip link show dev "$dev" >/dev/null 2>&1 && break
        sleep 2
      done
      docker exec "$c" ip link set dev "$dev" mtu "$mtu" >/dev/null 2>&1 ||
        { echo "Couldn't set the MTU of $dev on $sw."; fail=1; }
    done < "$saved/$sw/vxlan-mtu"
  fi
  echo "Restored $sw"
done
if [ -s "$saved/host-addrs" ]; then
  # Each host starts with its usual address; add back any a lab added.
  while read -r h addr; do
    [ -n "$h" ] || continue
    docker exec "$LAB-$h" ip -o -4 addr show dev eth1 | grep -q " $addr " && continue
    docker exec "$LAB-$h" ip addr add "$addr" dev eth1 >/dev/null 2>&1 ||
      { echo "Couldn't add $addr back on $h."; fail=1; }
  done < "$saved/host-addrs"
  echo "Restored the host addresses"
fi
if [ -s "$saved/links" ]; then
  while read -r node ifc q; do
    [ -n "$node" ] || continue
    docker exec "$LAB-$node" sh -c "tc qdisc replace dev $ifc root netem $q" >/dev/null 2>&1 ||
      { echo "Couldn't set the link settings on $node $ifc."; fail=1; }
  done < "$saved/links"
  echo "Restored the link settings (make links)"
fi
cat "$saved/lab-mode" > "$here/../fabric/configs/lab-mode" 2>/dev/null
if [ "$fail" -ne 0 ]; then
  echo "Some of the fabric didn't restore. Run make up for a working fabric, or rebuild yours by hand."
  exit 1
fi
echo "Restored. Run make check: BGP takes up to a minute to come back."
