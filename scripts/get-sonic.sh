#!/usr/bin/env bash
# Loads the SONiC virtual switch image that every lab uses.
# It runs by itself when the codespace is created. You can run it again any
# time with:  bash scripts/get-sonic.sh
set -euo pipefail

# The name the lab topologies use for the image.
IMAGE="${SONIC_IMAGE:-docker-sonic-vs:202511}"
# The SONiC release branch to download when no mirror copy is available.
BRANCH="${SONIC_BRANCH:-202511}"
# A pinned copy of the image kept in the course's GitHub packages, if one exists.
MIRROR="${SONIC_MIRROR:-ghcr.io/thefiresays/sonic-vs:202511}"
# The one SONiC build every student gets, and the checksum of its download, so
# two students never get different switches. Checked Dec 16, 2026.
BUILD_ID="${SONIC_BUILD_ID:-1308210}"
SHA256="${SONIC_SHA256:-2f5ab05bdda93418414ea8283bc943f199af6ba3590bf1687765dfef2956992d}"

# Docker starts alongside this script when a codespace is created, and can
# take a minute. Wait for it rather than fail.
for i in $(seq 1 60); do
  docker info >/dev/null 2>&1 && break
  [ "$i" = 1 ] && echo "Waiting for Docker to start..."
  sleep 2
done
if ! docker info >/dev/null 2>&1; then
  echo "Docker didn't start. Rebuild the codespace (Ctrl+Shift+P, Codespaces: Rebuild Container)." >&2
  exit 1
fi

if docker image inspect "$IMAGE" >/dev/null 2>&1; then
  echo "SONiC image is already loaded: $IMAGE"
  exit 0
fi

if [ -n "$MIRROR" ] && docker pull -q "$MIRROR" >/dev/null 2>&1; then
  docker tag "$MIRROR" "$IMAGE"
  echo "Loaded SONiC from the course mirror: $MIRROR"
  exit 0
fi

api="https://sonic-build.azurewebsites.net/api/sonic/artifacts?branchName=${BRANCH}&platform=vs&target=target/docker-sonic-vs.gz"
url="$api&buildId=${BUILD_ID}"
# The build server keeps old builds for a limited time. If the pinned build is
# gone, fall back to the newest build of the same branch rather than fail.
if [ -n "$BUILD_ID" ] && ! curl -fsS --connect-timeout 30 --max-time 60 -o /dev/null "$url"; then
  echo "The pinned SONiC build $BUILD_ID is no longer on the build server; using the newest $BRANCH build." >&2
  url="$api"; SHA256=""
fi
echo "Downloading SONiC (about 210 MB) from the SONiC build server..."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
# The build server sometimes drops a download partway, or stalls without
# dropping it. A stall under 50 KB/s for a minute counts as a drop. Try up to
# four times, picking up where the last try stopped when the server allows it.
got=no
for attempt in 1 2 3 4; do
  if curl -fsSL --connect-timeout 30 --speed-limit 50000 --speed-time 60 --retry 3 --retry-all-errors --retry-delay 5 -C - -o "$tmp/docker-sonic-vs.gz" "$url"; then
    got=yes; break
  fi
  echo "The download stopped (try $attempt of 4). Trying again..."
  # From the second failure on, start clean in case the server can't resume.
  if [ "$attempt" -ge 2 ]; then rm -f "$tmp/docker-sonic-vs.gz"; fi
  sleep $((attempt * 10))
done
if [ "$got" != yes ]; then
  echo "Couldn't download SONiC after 4 tries. Wait a few minutes and run: bash scripts/get-sonic.sh" >&2
  exit 1
fi
if [ -n "$SHA256" ] && ! echo "$SHA256  $tmp/docker-sonic-vs.gz" | sha256sum -c --quiet - >/dev/null 2>&1; then
  echo "The SONiC download doesn't match the pinned build. Run bash scripts/get-sonic.sh again." >&2
  exit 1
fi
loaded="$(docker load -i "$tmp/docker-sonic-vs.gz" | awk -F': ' '/Loaded image/{print $2}' | tail -1)"
docker tag "$loaded" "$IMAGE"
echo "SONiC image ready: $IMAGE"
