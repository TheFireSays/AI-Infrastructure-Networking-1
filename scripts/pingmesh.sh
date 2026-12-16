#!/usr/bin/env bash
# Pings every GPU host from every other one and prints a table.
# ok = all 3 pings answered, lost = none answered, 1/3 or 2/3 = some.
# Each host pair hashes onto one path through the fabric, so a broken path
# shows up as some pairs lost and others fine.
# Usage: bash scripts/pingmesh.sh   (or: make pingmesh)
#        COUNT=200 bash scripts/pingmesh.sh   (or: make pingmesh COUNT=200)
# With COUNT, each cell shows the percent of pings lost, so a link that drops
# a few packets in a hundred (a "gray" failure) shows up. 3 pings can't see that.

LAB="clab-fabric"
hosts=(gpu1 gpu2 gpu3 gpu4)
declare -A ip=([gpu1]=10.10.1.11 [gpu2]=10.10.2.11 [gpu3]=10.10.3.11 [gpu4]=10.10.4.11)

printf '%-10s' "from\\to"; for d in "${hosts[@]}"; do printf '%-7s' "$d"; done; echo
for s in "${hosts[@]}"; do
  printf '%-10s' "$s"
  for d in "${hosts[@]}"; do
    if [ "$s" = "$d" ]; then printf '%-7s' "-"; continue; fi
    if [ "${COUNT:-3}" -gt 3 ]; then
      got=$(docker exec "$LAB-$s" ping -c "$COUNT" -i 0.01 -W 1 -q "${ip[$d]}" 2>/dev/null | grep -o '[0-9.]*% packet loss' | cut -d% -f1)
      r=$(LC_ALL=C printf '%.1f%%' "${got:-100}")   # one decimal, so the columns line up
      printf '%-7s' "$r"; continue
    fi
    got=$(docker exec "$LAB-$s" ping -c 3 -i 0.2 -W 1 "${ip[$d]}" 2>/dev/null | grep -o '[0-9]* received' | cut -d' ' -f1)
    case "${got:-0}" in 3) r=ok ;; 0) r=lost ;; *) r="$got/3" ;; esac
    printf '%-7s' "$r"
  done
  echo
done
[ "${COUNT:-3}" -gt 3 ] && echo "Percent of $COUNT pings lost, from each row's host to each column's."
exit 0
