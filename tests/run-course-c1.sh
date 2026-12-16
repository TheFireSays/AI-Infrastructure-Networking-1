#!/usr/bin/env bash
# Runs one Course 1 module's lab the way a student would: every command block
# in course/c1-*/mNN-*/lab/README.md, in order, on a fresh fabric.
# Usage: bash tests/run-course-c1.sh m03
# Some modules end with a step the student does by hand (a ticket fix); those
# steps are scripted below from the lab's own answer key.
here="$(cd "$(dirname "$0")" && pwd)"; cd "$here/.." || exit 1
mod="${1:?give a module, such as m03}"
readme=$(ls course/c1-*/"$mod"-*/lab/README.md 2>/dev/null | head -1)
[ -f "$readme" ] || { echo "no lab README for $mod"; exit 1; }
out_dir=/tmp/course-$mod; source tests/lib-readme.sh
say "# Course 1 $mod lab, run as a student" "" "From \`$readme\`." ""
python3 - "$readme" > "$out_dir/blocks" <<'PY'
import re, sys
text = open(sys.argv[1]).read()
for node, mode, body in re.findall(r"<!-- on: (\S+) (\S+) -->\n```(?:bash)?\n(.*?)```", text, re.S):
    lines = [l for l in body.splitlines() if l.strip()]
    if mode == "vtysh":
        print(f"{node}\t{mode}\t" + "\\n".join(lines))
    else:
        for l in lines:
            print(f"{node}\t{mode}\t{l}")
PY
# What a student already has running when they start this module.
i=0
case "$mod" in
  m07)  # the module wraps Lab 03 and leaves BFD on from it
    i=$((i+1)); run_one "$i" codespace shell "make up"
    i=$((i+1)); run_one "$i" codespace shell "make check"
    python3 - labs/03-bfd/README.md > "$out_dir/pre" <<'PY2'
import re, sys
text = open(sys.argv[1]).read()
for node, mode, body in re.findall(r"<!-- on: (\S+) (\S+) -->\n```(?:bash)?\n(.*?)```", text, re.S):
    lines = [l for l in body.splitlines() if l.strip()]
    if mode == "vtysh":
        print(f"{node}\t{mode}\t" + "\\n".join(lines))
    else:
        for l in lines:
            print(f"{node}\t{mode}\t{l}")
PY2
    say "## Lab 03 first (BFD), as the module asks" ""
    while IFS=$'\t' read -r node mode cmd; do i=$((i+1)); run_one "$i" "$node" "$mode" "$cmd"; done < "$out_dir/pre"
    say "## Module 7's own steps" ""
    ;;
  m11)
    i=$((i+1)); run_one "$i" codespace shell "make up"
    i=$((i+1)); run_one "$i" codespace shell "make check" ;;
esac
while IFS=$'\t' read -r node mode cmd; do
  i=$((i+1)); run_one "$i" "$node" "$mode" "$cmd"
done < "$out_dir/blocks"

# The student's own fix, from the answer key.
case "$mod" in
  m06)
    i=$((i+1)); run_one "$i" codespace shell "docker exec clab-fabric-leaf2 vtysh -c 'configure terminal' -c 'router bgp 65102' -c 'neighbor 10.0.1.2 remote-as 65100' -c 'end' -c 'write memory'"
    i=$((i+1)); run_one "$i" codespace shell "sleep 30; make grade"
    ;;
  m11)
    i=$((i+1)); run_one "$i" codespace shell "wc -l rtt.txt; sort -n rtt.txt | awk '{a[NR]=\$1} END {print \"p50\", a[int(NR*0.5)], \"p99\", a[int(NR*0.99)], \"max\", a[NR]}'"
    ;;
esac
say "## Summary" "" "$i commands run."
exit 0
