#!/bin/bash
# Lab helpers for the SONiC virtual switch.
#
# On a real SONiC switch each service (BGP, the databases, the switch state
# service) runs in its own Docker container, and the "show" and "config"
# commands reach them with "sudo docker exec ...". In this lab the whole switch
# is ONE container, so there is no sudo and no docker inside it. Without help,
# commands like "show ip bgp summary" and "show ip route" fail.
#
# These two small stand-ins let those commands run exactly as they would on a
# real switch. Nothing here changes how the switch forwards traffic.

# sudo: you are already root in the lab switch, so just run the command.
cat > /usr/local/bin/sudo <<'SH'
#!/bin/bash
while [[ "$1" == -* ]]; do shift; done
exec "$@"
SH

# docker: answer the few questions the SONiC CLI asks, as if BGP ran in a
# container named "bgp" (which is what the real switch has).
cat > /usr/local/bin/docker <<'SH'
#!/bin/bash
case "$1" in
  ps)
    if [[ "$*" == *--format* ]]; then
      printf 'docker-fpm-frr:latest\tbgp\n'
    else
      echo "CONTAINER ID   IMAGE                   COMMAND   CREATED   STATUS   PORTS   NAMES"
      echo "000000000001   docker-fpm-frr:latest   lab       -         Up               bgp"
    fi ;;
  images)
    printf 'REPOSITORY\tTAG\tIMAGE ID\tSIZE\n'
    printf 'docker-sonic-vs\t202511\t(this lab switch)\t-\n' ;;
  exec)
    shift
    while [[ "$1" == -* ]]; do shift; done
    shift   # container name: everything runs in this one container
    exec "$@" ;;
  *)
    echo "Lab switch: docker is not available inside the switch." >&2
    exit 1 ;;
esac
SH

chmod +x /usr/local/bin/sudo /usr/local/bin/docker
command -v rvtysh >/dev/null 2>&1 || ln -sf "$(command -v vtysh)" /usr/local/bin/rvtysh

# "show version" expects two fields the virtual switch image leaves out.
v=/etc/sonic/sonic_version.yml
grep -q '^debian_version:' "$v" || echo "debian_version: '$(cat /etc/debian_version)'" >> "$v"
grep -q '^kernel_version:' "$v" || echo "kernel_version: '$(uname -r)'" >> "$v"
