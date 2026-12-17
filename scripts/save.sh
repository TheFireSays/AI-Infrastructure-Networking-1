#!/usr/bin/env bash
# Saves every switch's configuration to the folder saved/ in this repo, so you
# can rebuild the fabric as you left it after the codespace stops or after
# make down. Saves the SONiC config (ports, addresses, MTU), the routing
# config (BGP, BFD), each switch's ECMP hash setting, and the link speeds,
# loss, delays and queues set with make links.
# Usage: make save       (then later: make restore)
here="$(cd "$(dirname "$0")" && pwd)"
source "$here/hosts.sh"
need_fabric
out="$here/../saved"
tmp="$out.new"
rm -rf "$tmp"; mkdir -p "$tmp"
fail=0
for sw in "${SWITCHES[@]}"; do
  mkdir -p "$tmp/$sw"
  docker exec "$LAB-$sw" vtysh -c 'write memory' >/dev/null 2>&1
  docker exec "$LAB-$sw" config save -y >/dev/null 2>&1
  if ! docker cp "$LAB-$sw:/etc/sonic/config_db.json" "$tmp/$sw/config_db.json" >/dev/null 2>&1; then
    echo "Couldn't copy $sw's SONiC config."; fail=1; continue
  fi
  # The routing config as it runs now, without the two header lines vtysh adds.
  docker exec "$LAB-$sw" vtysh -c 'show running-config' 2>/dev/null |
    grep -v -e '^Building configuration' -e '^Current configuration' > "$tmp/$sw/frr.conf"
  if docker exec "$LAB-$sw" pgrep -x bfdd >/dev/null 2>&1; then touch "$tmp/$sw/bfdd-running"; fi
  # The ECMP hash setting lives in the kernel, not in either config file.
  docker exec "$LAB-$sw" sysctl -n net.ipv4.fib_multipath_hash_policy > "$tmp/$sw/hash-policy" 2>/dev/null ||
    rm -f "$tmp/$sw/hash-policy"
  echo "Saved $sw"
done
# What make links set: one line per link end, "node interface netem-settings".
: > "$tmp/links"
for l in "${LINKS_ORDER[@]}"; do
  for end in ${LINKS[$l]}; do
    node=${end%%:*}; ifc=${end#*:}
    q=$(docker exec "$LAB-$node" tc qdisc show dev "$ifc" 2>/dev/null | grep '^qdisc netem' |
        sed 's/^qdisc netem [0-9a-f]*: root refcnt [0-9]* //')
    [ -n "$q" ] && echo "$node $ifc $q" >> "$tmp/links"
  done
done
[ -s "$tmp/links" ] && echo "Saved the link settings (make links)"
cat "$here/../fabric/configs/lab-mode" > "$tmp/lab-mode" 2>/dev/null || echo full > "$tmp/lab-mode"
if [ "$fail" -ne 0 ]; then
  rm -rf "$tmp"
  echo "Nothing was saved. Check the fabric is running (make check) and try again."
  exit 1
fi
rm -rf "$out"; mv "$tmp" "$out"
echo "Saved the fabric to saved/. After a stop or make down, run: make restore"
