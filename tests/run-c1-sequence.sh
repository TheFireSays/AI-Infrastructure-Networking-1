#!/usr/bin/env bash
# Runs every Course 1 lab in course order on one fabric, the way one student
# works through the course in one codespace, with two stops and resumes on
# the way (make save, every node stopped as a codespace stop does, make
# restore). Each module's own test runs as it does on its own; what this adds
# is the order: settings one lab leaves behind meet the next lab, and a hand-
# built fabric has to come back after a stop.
# Writes a Markdown report and a one-line-per-step summary in $SUMMARY (if set).
# Usage: bash tests/run-c1-sequence.sh > report.md
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/.."
cd "$root" || exit 1
logs=${LOGS:-/tmp/c1-sequence}; rm -rf "$logs"; mkdir -p "$logs"
summary=${SUMMARY:-$logs/summary.md}
fail=0; n=0
say() { printf '%s\n' "$@"; }
row() { printf '| %s | %s | %s |\n' "$1" "$2" "$3" >> "$summary"; }
printf '| Step | What | Result |\n| --- | --- | --- |\n' > "$summary"

step() { # description, command...
  local d="$1"; shift; n=$((n+1))
  local log="$logs/$(printf '%02d' "$n").md" start rc
  start=$(date +%s)
  say "## $n. $d" ""
  # timeout starts programs, not this script's functions, so it runs each
  # step through a child bash, which gets the functions exported below.
  timeout 3000 bash -c '"$@"' step "$@" > "$log" 2>&1; rc=$?
  local mins=$(( ($(date +%s) - start + 59) / 60 ))
  tail -15 "$log" | sed 's/^/    /'
  say ""
  if [ "$rc" -eq 0 ]; then row "$n" "$d" "pass ($mins min)"; else row "$n" "$d" "FAIL, exit $rc ($mins min)"; fail=1; fi
}

course() { bash tests/run-course-c1.sh "$1"; }
lab() { bash "tests/run-$1.sh"; }
# What the student finds when they start the next lab. If the last lab left
# the fabric broken, say so (that's what this test is for), then reset so the
# rest of the sequence still runs.
carry_on() {
  if bash scripts/fabric-check.sh; then echo "Fabric healthy going into the next lab."
  else echo "The fabric was not healthy going into the next lab; resetting."; make reset >/dev/null 2>&1; bash scripts/fabric-check.sh; return 1; fi
}
stop_and_resume() {
  make save || return 1
  echo "Stopping every node, as a codespace stop does."
  docker ps -q --filter name=clab-fabric- | xargs -r docker stop -t 5
  make restore || return 1
  bash scripts/fabric-check.sh
}

# Lab 8A leaves gpu2 and gpu4 on the overlay, so after a stop the check is
# that the overlay came back, jumbo frames included, not the routed fabric.
stop_and_resume_overlay() {
  make save || return 1
  echo "Stopping every node, as a codespace stop does."
  docker ps -q --filter name=clab-fabric- | xargs -r docker stop -t 5
  make restore || return 1
  local ok=no
  for _ in $(seq 1 24); do
    docker exec clab-fabric-gpu2 ping -c 2 -W 2 -M do -s 8972 192.168.100.14 >/dev/null 2>&1 && { ok=yes; break; }
    sleep 5
  done
  if [ "$ok" = yes ]; then echo "PASS  gpu2 reaches gpu4 over the overlay with a 9000-byte packet"
  else echo "FAIL  gpu2 cannot reach gpu4 over the overlay with a 9000-byte packet"; return 1; fi
  if docker exec clab-fabric-gpu1 ping -c 3 -W 2 10.10.3.11 >/dev/null 2>&1; then echo "PASS  gpu1 reaches gpu3 on the routed fabric"
  else echo "FAIL  gpu1 cannot reach gpu3 on the routed fabric"; return 1; fi
}

export -f course lab carry_on stop_and_resume stop_and_resume_overlay

say "# Course 1 labs in order, with stops and resumes" ""
step "Module 0 lab" course m00
step "Module 1 lab" course m01
step "Module 2 lab" course m02
step "Module 3 lab" course m03
step "Module 4 lab" course m04
step "Module 5 lab" course m05
step "Module 6 lab (ticket on the finished fabric)" course m06
step "Module 6, Lab 6A: build the fabric by hand on blank switches" bash -c 'make blank && bash tests/run-lab01.sh'
step "Stop and resume the hand-built fabric" stop_and_resume
step "Module 6, Lab 6B: ECMP on the restored fabric" lab lab04
step "Module 7 lab, with Lab 7B (BFD)" course m07
step "Fabric going into Lab 7A" carry_on
step "Module 7, Lab 7A: MTU and PMTUD" lab lab02
step "Fabric going into Lab 8A" carry_on
step "Module 8, Lab 8A: VXLAN and EVPN" lab lab06
step "Stop and resume after the overlay" stop_and_resume_overlay
step "Start over before Lab 9A, as Lab 8A says (make reset)" bash -c 'make reset >/dev/null && bash scripts/fabric-check.sh'
step "Module 9, Lab 9A: load balancing" lab lab07
step "Fabric going into Lab 10A" carry_on
step "Module 10, Lab 10A: incast" lab lab08
step "Module 11 lab, Part 1" course m11
step "Fabric going into Lab 11A" carry_on
step "Module 11, Lab 11A: gray link" lab lab09
step "Fabric going into the capstone" carry_on
step "Module 12, capstone" lab lab10

say "## Summary" ""
cat "$summary"
exit $fail
