#!/usr/bin/env bash
# Every few seconds, print the TCP state of the busiest connection from one
# lab host to an address: the retransmit timer (rto, in ms), how many times it
# has doubled (backoff), bytes acknowledged so far, and how long ago (ms) the
# last packet was sent and the last ACK arrived.
# Usage: bash scripts/tcp-watch.sh gpu1 10.10.3.11 [seconds between lines] [lines]
set -euo pipefail
h=${1:?usage: $0 gpuN address [interval] [count]}; dst=${2:?address}
every=${3:-5}; count=${4:-16}
here=$(cd "$(dirname "$0")" && pwd)
for i in $(seq 1 "$count"); do
  printf 't=%3ss ' $((i * every))
  bash "$here/on-host.sh" "$h" ss -tin dst "$dst" | awk '
    { ba = 0; out = ""
      for (i = 1; i <= NF; i++) {
        if ($i ~ /^bytes_acked:/) { split($i, a, ":"); ba = a[2] + 0 }
        if ($i ~ /^(rto|backoff|bytes_acked|lastsnd|lastack):/) out = out " " $i
      }
      if (ba > m) { m = ba; best = out } }
    END { print (best == "" ? " no connection" : best) }'
  sleep "$every"
done
