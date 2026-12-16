#!/usr/bin/env bash
# Runs once when the codespace is created. You can run it again any time with:
#   bash scripts/post-create.sh
set -uo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"

# 1. The course's lab steps start with: cd ~/accelerator-networking
ln -sfn "$here" "$HOME/accelerator-networking"

# 2. lspci, for Course 1 module 1.
if ! command -v lspci >/dev/null 2>&1; then
  sudo apt-get update -qq >/dev/null 2>&1 && sudo apt-get install -y -qq pciutils >/dev/null 2>&1 \
    && echo "Installed pciutils (lspci)." || echo "Couldn't install pciutils; only Course 1 module 1 uses it."
fi

# 3. Docker. It starts alongside this script and can take a minute. On some
#    host kernels the old iptables tables are missing and Docker won't start;
#    switching to the newer nftables tools fixes that.
for i in $(seq 1 30); do docker info >/dev/null 2>&1 && break; sleep 2; done
if ! docker info >/dev/null 2>&1; then
  echo "Docker isn't up yet; trying it with nftables..."
  sudo update-alternatives --set iptables /usr/sbin/iptables-nft >/dev/null 2>&1
  sudo update-alternatives --set ip6tables /usr/sbin/ip6tables-nft >/dev/null 2>&1
  sudo pkill dockerd >/dev/null 2>&1; sudo pkill containerd >/dev/null 2>&1; sleep 2
  /usr/local/share/docker-init.sh true >/dev/null 2>&1 &
  for i in $(seq 1 45); do docker info >/dev/null 2>&1 && break; sleep 2; done
fi

# 4. The SONiC switch image every lab uses.
bash "$here/scripts/get-sonic.sh"
