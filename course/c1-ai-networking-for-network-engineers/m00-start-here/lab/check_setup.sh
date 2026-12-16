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
if command -v git >/dev/null 2>&1; then
    ok "git" "$(git --version | awk '{print $3}')"
else
    missing "git" "install with: sudo apt install git"
fi

if command -v docker >/dev/null 2>&1; then
    if docker info >/dev/null 2>&1; then
        ok "docker" "$(docker --version | awk '{print $3}' | tr -d ,) (daemon reachable)"
    else
        missing "docker" "installed, but the daemon isn't reachable: start it, or add yourself to the docker group"
    fi
else
    missing "docker" "the fabric runs in it; the course codespace includes it, so rebuild the codespace"
fi

if command -v containerlab >/dev/null 2>&1; then
    ok "containerlab" "$(containerlab version 2>/dev/null | awk '/version:/{print $2; exit}')"
else
    missing "containerlab" "starts the fabric; the course codespace includes it, so rebuild the codespace"
fi

if command -v make >/dev/null 2>&1; then
    ok "make" "runs the lab commands (make up, make check)"
else
    missing "make" "install with: sudo apt install make"
fi
echo

echo "Information only (not needed in Course 1)"
if command -v python3 >/dev/null 2>&1; then
    info "python3" "present; no Course 1 lab asks you to run it"
fi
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
    echo "Result: $MISSING item(s) missing. In the course codespace, rebuild it (Ctrl+Shift+P, then Codespaces: Rebuild Container)."
fi
