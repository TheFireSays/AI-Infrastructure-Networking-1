# Shared by the Course 1 lab tests: run every tagged block of a lab README in
# order, keep each command's output, and check promises against them.
# Usage: source tests/lib-readme.sh; run_blocks labs/07-x/README.md; expect_nth ...
fail=0
say() { printf '%s\n' "$@"; }
out_dir=${out_dir:-/tmp/labtest}; rm -rf "$out_dir"; mkdir -p "$out_dir"

run_blocks() { # readme
  python3 - "$1" > "$out_dir/blocks" <<'PY'
import re, sys
text = open(sys.argv[1]).read()
for node, mode, body in re.findall(r"<!-- on: (\S+) (\S+) -->\n```\n(.*?)```", text, re.S):
    lines = [l for l in body.splitlines() if l.strip()]
    if mode == "vtysh":
        print(f"{node}\t{mode}\t" + "\\n".join(lines))
    else:
        for l in lines:
            print(f"{node}\t{mode}\t{l}")
PY
  local i=${i:-0} node mode cmd out rc
  while IFS=$'\t' read -r node mode cmd; do
    i=$((i+1)); run_one "$i" "$node" "$mode" "$cmd"
    declare -F after_cmd >/dev/null && after_cmd "$i"
  done < "$out_dir/blocks"
  i_last=$i
}

run_one() { # n node mode cmd
  local out rc
  if [ "$2" = codespace ]; then
    out="$(timeout 600 bash -c "$4" 2>&1 < /dev/null)"; rc=$?
  elif [ "$3" = vtysh ]; then
    out="$(printf '%b\n' "$4" | timeout 60 docker exec -i "clab-fabric-$2" vtysh 2>&1)"; rc=$?
  else
    out="$(timeout 120 docker exec "clab-fabric-$2" bash -c "$4" 2>&1 < /dev/null)"; rc=$?
  fi
  printf '%s\n' "$out" > "$out_dir/$1.out"
  printf '%s\t%b\n' "$2" "$4" > "$out_dir/$1.cmd"
  say "### $1. on $2 ($3, exit $rc)" "" '```' "$(printf '%b' "$4")" '```' "" '```' "$out" '```' ""
}

nth() { grep -l -F -- "$1" $(ls "$out_dir"/*.cmd | sort -V) 2>/dev/null | sed -n "${2}p"; }
out_of() { local f; f=$(nth "$1" "$2"); [ -n "$f" ] && echo "${f%.cmd}.out"; }
expect_nth() { # command substring, which match, extended regex, description
  local f; f=$(out_of "$1" "$2")
  if [ -z "$f" ]; then say "- FAIL: no command #$2 matching \`$1\`"; fail=1; return; fi
  if grep -q -E -- "$3" "$f"; then say "- PASS: $4"; else say "- FAIL: $4 (looked for /$3/)"; fail=1; fi
}
check() { # condition-as-exit-code description
  if eval "$1"; then say "- PASS: $2"; else say "- FAIL: $2"; fail=1; fi
}
# From a "make counters" output: TX_PKTS of switch port.
ctr_tx() { awk -v s="$2" -v p="$3" '$1==s && $2==p {print $5+0}' "$1"; }
ctr_drops() { awk -v s="$2" -v p="$3" '$1==s && $2==p {print $6+0}' "$1"; }
# From a traffic or allreduce output: "TCP resent N packets"
retrans_of() { grep -o 'TCP resent [0-9]*' "$1" | awk '{print $3+0}'; }
total_of() { grep -oE '(took about|Total time:) [0-9.]+' "$1" | grep -oE '[0-9.]+$'; }
finish() { # lab name
  say "" "## Fabric check after the lab" "" '```'
  bash scripts/fabric-check.sh > "$out_dir/check.txt" 2>&1 || fail=1
  cat "$out_dir/check.txt"; say '```' ""
  if [ "$fail" = 0 ]; then say "$1 behaved as written."; else say "$1 did NOT behave as written."; fi
  exit "$fail"
}
# The Nth command that is exactly this line (so "make counters" doesn't match
# "make counters-clear").
outx() { local f; f=$(grep -l -x -F -- "codespace	$1" $(ls "$out_dir"/*.cmd | sort -V) 2>/dev/null | sed -n "${2}p"); [ -n "$f" ] && echo "${f%.cmd}.out"; }
