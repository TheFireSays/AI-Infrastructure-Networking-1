#!/usr/bin/env bash
# A ring all-reduce across the four GPU hosts, the way NCCL runs one, played
# with iperf3 flows. The message of SIZE bytes is cut into 4 chunks. There are
# 2 x (4 - 1) = 6 rounds (3 reduce-scatter, 3 all-gather); in every round each
# host sends one chunk to the next host in the ring, all at once, and the next
# round starts only when the slowest of the four has finished. That waiting is
# exactly why a ring runs at the speed of its slowest hop.
#
#   make allreduce SIZE=200M                     ring gpu1 > gpu2 > gpu3 > gpu4 > gpu1
#   make allreduce SIZE=200M RING="gpu1 gpu3 gpu2 gpu4"
#
# It prints each round's time and slowest hop, then algbw and busbw as
# nccl-tests would. No GPUs, no NCCL: the data isn't really added up, but the
# bytes on the wire and the waiting are the same.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); cd "$here/.."
source "$here/hosts.sh"
need_fabric

SIZE=${SIZE:-200M}
read -r -a ring <<< "${RING:-gpu1 gpu2 gpu3 gpu4}"
n=${#ring[@]}
[ "$n" = 4 ] || { echo "RING must list all four hosts, for example RING=\"gpu1 gpu3 gpu2 gpu4\""; exit 1; }
bytes=$(to_bytes "$SIZE")
chunk=$(( bytes / n ))
rounds=$(( 2 * (n - 1) ))
receivers_up

echo "Ring all-reduce of $SIZE over ${ring[*]} (back to ${ring[0]})"
echo "Each round, every host sends one $(awk -v c=$chunk 'BEGIN{printf "%.1f", c/1e6}') MB chunk to the next host."
echo
printf '%-7s %-16s %9s %8s   %s\n' ROUND PHASE SECONDS RETRANS "SLOWEST HOP"
start=$(date +%s.%N)
for r in $(seq 1 $rounds); do
  phase="reduce-scatter"; [ "$r" -gt $((n - 1)) ] && phase="all-gather"
  t0=$(date +%s.%N)
  for i in $(seq 0 $((n - 1))); do
    s=${ring[$i]}; d=${ring[$(( (i + 1) % n ))]}
    send_bg "$s" "$d" "$chunk" "ar$r"
  done
  sleep 0.3
  wait_flows "${ring[@]}"
  t1=$(date +%s.%N)
  slow=0; who=""; rr=0
  for i in $(seq 0 $((n - 1))); do
    s=${ring[$i]}; d=${ring[$(( (i + 1) % n ))]}
    res=$(flow_result "$s" "$d" "ar$r")
    [ "$res" = fail ] && { who="$s to $d failed"; slow=999; continue; }
    sec=${res%% *}; rr=$(( rr + ${res##* } ))
    if awk -v a="$sec" -v b="$slow" 'BEGIN { exit !(a > b) }'; then slow=$sec; who="$s to $d ($sec s)"; fi
  done
  printf '%-7s %-16s %9s %8s   %s\n' "$r" "$phase" "$(awk -v a=$t0 -v b=$t1 'BEGIN{printf "%.2f", b-a}')" "$rr" "$who"
  tr=$(( ${tr:-0} + rr ))
done
end=$(date +%s.%N)
awk -v a="$start" -v b="$end" -v S="$bytes" -v n="$n" 'BEGIN {
  t = b - a; alg = S / t; bus = alg * 2 * (n - 1) / n
  printf "\nTotal time: %.2f s\n", t
  printf "algbw = SIZE / time       = %.1f MB/s (%.0f Mbit/s)\n", alg / 1e6, alg * 8 / 1e6
  printf "busbw = algbw x 2(N-1)/N  = %.1f MB/s (%.0f Mbit/s)\n", bus / 1e6, bus * 8 / 1e6
  print  "Compare busbw with the speed of the slowest link in the ring."
}'
echo "TCP resent ${tr:-0} packets in all (RETRANS). A healthy fabric shows tens; a lossy link shows thousands. The switch DROPS counters show where packets were really dropped."
mkdir -p results
echo "$SIZE,${RING:-gpu1 gpu2 gpu3 gpu4},$(awk -v a=$start -v b=$end 'BEGIN{printf "%.2f", b-a}'),${tr:-0}" >> results/allreduce.csv
