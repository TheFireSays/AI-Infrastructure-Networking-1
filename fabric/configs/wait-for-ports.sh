# Waits until SONiC has created the switch port named in $1.
# A sonic-vs switch needs about 30 seconds after deploy to create its ports.
port="$1"
for i in $(seq 1 120); do
  if ip link show "$port" >/dev/null 2>&1; then
    sleep 5
    exit 0
  fi
  sleep 2
done
echo "Port $port did not appear after 4 minutes" >&2
exit 1
