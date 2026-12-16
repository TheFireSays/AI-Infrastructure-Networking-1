#!/usr/bin/env bash
# Runs a command from the codespace inside one lab host's network, so the
# codespace's RDMA tools use that host's address and RDMA device.
# Usage: bash scripts/on-host.sh gpu1 rping -s -a 10.10.1.11 -v
set -euo pipefail
h=${1:?usage: $0 gpuN command...}; shift
pid=$(docker inspect -f '{{.State.Pid}}' "clab-fabric-$h") || { echo "No host $h. Run 'make up' first."; exit 1; }
SUDO=; [ "$(id -u)" = 0 ] || SUDO=sudo
# nstat keeps its "since last time" counters in a file under /tmp, which all
# hosts share here; give each host its own so their counters don't mix.
exec $SUDO env NSTAT_HISTORY="/tmp/.nstat-$h" nsenter -t "$pid" -n "$@"
