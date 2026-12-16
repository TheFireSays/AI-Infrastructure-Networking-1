#!/usr/bin/env bash
# Runs every command in tests/cheatsheet-commands.txt on one switch and writes
# a Markdown report with the exit code and the start of the output.
# Usage: bash tests/run-cheatsheet.sh [node] > report.md
node="${1:-leaf1}"
c="clab-fabric-$node"
here="$(cd "$(dirname "$0")" && pwd)"
echo "# Cheatsheet command results on $node"
echo
echo "SONiC build: $(docker exec "$c" bash -c "grep -E 'build_version|sonic_os_version' /etc/sonic/sonic_version.yml" 2>/dev/null | tr '\n' ' ')"
echo
while IFS= read -r cmd; do
  case "$cmd" in ''|'#'*) continue ;; esac
  out="$(timeout 60 docker exec "$c" bash -c "$cmd" 2>&1)"
  rc=$?
  echo "## \`$cmd\`"
  echo
  echo "exit code: $rc"
  echo
  echo '```'
  printf '%s\n' "$out" | head -25
  echo '```'
  echo
done < "$here/cheatsheet-commands.txt"
