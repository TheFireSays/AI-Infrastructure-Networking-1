#!/usr/bin/env bash
# Course 1 lab machine check.
# Reports what this machine has for the Course 1 labs. It changes nothing
# and installs nothing; each line ends in OK, MISSING or INFO.
#
# Usage: bash check_setup.sh

set -u

ok()      { printf '  %-28s OK       %s\n' "$1" "$2"; }
missing() { printf '  %-28s MISSING  %s\n' "$1" "$2"; MISSING=$((MISSING + 1)); }
info()    { printf '  %-28s INFO     %s\n' "$1" "$2"; }

MISSING=0

echo "Course 1 lab machine check"
echo

echo "Operating system"
if [ -r /etc/os-release ]; then
    . /etc/os-release
    ok "Distribution" "${PRETTY_NAME:-unknown}"
else
    missing "Distribution" "/etc/os-release not found; the labs assume the course codespace"
fi

if [ "${CODESPACES:-}" = "true" ]; then
    info "Environment" "GitHub Codespaces"
elif grep -qi microsoft /proc/version 2>/dev/null; then
    info "Environment" "WSL2: fine for Course 1. Keep lab files under ~, not /mnt/c."
    case "$PWD" in
        /mnt/*) info "Working directory" "You are on a Windows-mounted path ($PWD); move to ~ for speed." ;;
    esac
else
    info "Environment" "Native Linux or a VM"
fi
echo

echo "Required for every lab"
if command -v python3 >/dev/null 2>&1; then
    PYV=$(python3 -c 'import sys; print("%d.%d.%d" % sys.version_info[:3])')
    if python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)'; then
        ok "python3" "$PYV"
    else
        missing "python3" "$PYV found; 3.9 or later needed"
    fi
else
    missing "python3" "install with: sudo apt install python3"
fi

if command -v git >/dev/null 2>&1; then
    ok "git" "$(git --version | awk '{print $3}')"
else
    missing "git" "install with: sudo apt install git"
fi
echo

echo "Needed later in Course 1"
if command -v docker >/dev/null 2>&1; then
    if docker info >/dev/null 2>&1; then
        ok "docker" "$(docker --version | awk '{print $3}' | tr -d ,) (daemon reachable)"
    else
        missing "docker" "installed, but the daemon isn't reachable: start it, or add yourself to the docker group"
    fi
else
    missing "docker" "needed for module 6 and later; the course codespace includes it, so rebuild the codespace"
fi

if command -v lspci >/dev/null 2>&1; then
    ok "lspci" "for module 1, part 3"
else
    missing "lspci" "install with: sudo apt install pciutils (module 1, part 3)"
fi
echo

echo "Information only (not needed in Course 1)"
if command -v nvidia-smi >/dev/null 2>&1; then
    info "nvidia-smi" "found: you can run module 1's topology command on real hardware"
else
    info "nvidia-smi" "not found: expected; the labs use sample output"
fi

if [ -d /sys/module/siw ]; then
    info "siw (SoftiWARP)" "kernel module loaded: ready for Course 2's RDMA labs"
elif [ "${CODESPACES:-}" = "true" ]; then
    info "siw (SoftiWARP)" "not loaded yet; Course 2's lab 0 loads it"
elif modinfo siw >/dev/null 2>&1; then
    info "siw (SoftiWARP)" "kernel module available, but Course 2's RDMA labs run in the course codespace"
else
    info "siw (SoftiWARP)" "not on this machine: expected; Course 2's RDMA labs run in the course codespace"
fi
echo

if [ "$MISSING" -eq 0 ]; then
    echo "Result: ready for Course 1."
else
    echo "Result: $MISSING item(s) missing. Python and git are needed now; the rest can wait until the module that uses them."
fi
