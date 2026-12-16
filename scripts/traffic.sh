#!/usr/bin/env bash
# Sends a ready-made traffic pattern between the GPU hosts and prints a flow
# log: who sent how much to whom, how long it took and how fast it went.
# It plays the network side of a GPU job with iperf3 flows; no GPUs needed.
#
#   make traffic PATTERN=ring SIZE=50M        each host sends SIZE to the next: gpu1>gpu2>gpu3>gpu4>gpu1
#   make traffic PATTERN=alltoall SIZE=60M    each host sends SIZE/3 to each of the other three
#   make traffic PATTERN=pipeline SIZE=50M    stage to stage: gpu1>gpu2>gpu3>gpu4
#   make traffic PATTERN=incast SIZE=50M      gpu1, gpu2 and gpu4 all send SIZE to gpu3
#   make traffic PATTERN=pair FROM=gpu1 TO=gpu3 SIZE=200M
#   make traffic PATTERN=split SIZE=200M      one transfer over two NICs: gpu1 sends half to gpu3, gpu2 the other half to gpu4
#
# The flow log is also saved as results/flows-PATTERN.csv for your worksheet.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); cd "$here/.."
source "$here/hosts.sh"
need_fabric

PATTERN=${PATTERN:-${1:-ring}}
SIZE=${SIZE:-50M}
bytes=$(to_bytes "$SIZE")
flows=()   # "from to bytes"
case $PATTERN in
  ring)     flows=("gpu1 gpu2 $bytes" "gpu2 gpu3 $bytes" "gpu3 gpu4 $bytes" "gpu4 gpu1 $bytes") ;;
  pipeline) flows=("gpu1 gpu2 $bytes" "gpu2 gpu3 $bytes" "gpu3 gpu4 $bytes") ;;
  incast)   flows=("gpu1 gpu3 $bytes" "gpu2 gpu3 $bytes" "gpu4 gpu3 $bytes") ;;
  alltoall)
    part=$(( bytes / 3 ))
    for s in "${HOSTS[@]}"; do for d in "${HOSTS[@]}"; do
      [ "$s" = "$d" ] || flows+=("$s $d $part")
    done; done ;;
  split)
    half=$(( bytes / 2 ))
    flows=("gpu1 gpu3 $half" "gpu2 gpu4 $half") ;;
  pair)
    FROM=${FROM:-gpu1}; TO=${TO:-gpu3}
    [ -n "${IP[$FROM]:-}" ] && [ -n "${IP[$TO]:-}" ] && [ "$FROM" != "$TO" ] || { echo "FROM and TO must be two different hosts, gpu1 to gpu4."; exit 1; }
    flows=("$FROM $TO $bytes") ;;
  *) echo "Unknown PATTERN '$PATTERN'. Use ring, alltoall, pipeline, incast, split or pair."; exit 1 ;;
esac

receivers_up
senders=$(printf '%s\n' "${flows[@]}" | awk '{print $1}' | sort -u)
echo "Pattern: $PATTERN, ${#flows[@]} flows, sending now..."
t0=$(date +%s.%N)
for f in "${flows[@]}"; do set -- $f; send_bg "$1" "$2" "$3" "$PATTERN"; done
sleep 0.5
wait_flows $senders
t1=$(date +%s.%N)

mkdir -p results
csv="results/flows-$PATTERN.csv"
echo "from,to,MB,seconds,Mbit_per_s,retransmits" > "$csv"
printf '\n%-6s %-6s %10s %9s %11s %8s\n' FROM TO MB SECONDS "Mbit/s" RETRANS
slow=0; slowest=""
for f in "${flows[@]}"; do
  set -- $f
  r=$(flow_result "$1" "$2" "$PATTERN")
  mb=$(awk -v b="$3" 'BEGIN { printf "%.1f", b / 1e6 }')
  if [ "$r" = fail ]; then
    printf '%-6s %-6s %10s %9s %11s %8s\n' "$1" "$2" "$mb" "-" "failed" "-"
    echo "$1,$2,$mb,,," >> "$csv"; continue
  fi
  set -- $1 $2 $r
  printf '%-6s %-6s %10s %9s %11s %8s\n' "$1" "$2" "$mb" "$3" "$4" "$5"
  echo "$1,$2,$mb,$3,$4,$5" >> "$csv"
  retr=$(( ${retr:-0} + $5 ))
  if awk -v a="$3" -v b="$slow" 'BEGIN { exit !(a > b) }'; then slow=$3; slowest="$1 to $2"; fi
done
total=$(awk -v a="$t0" -v b="$t1" 'BEGIN { printf "%.2f", b - a }')
echo
echo "Slowest flow: $slowest, $slow s. The whole pattern took about $total s."
echo "TCP resent ${retr:-0} packets in all (RETRANS). TCP resends what it thinks was lost or late; the switch DROPS counters show where packets were really dropped."
echo "Saved the flow log to $csv"
