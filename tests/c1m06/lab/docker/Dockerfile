# Four of these make a small "cluster" for Lab 6, Part 3.
# Ubuntu 24.04's python3 is 3.12, which matches its python3-mpi4py package.
FROM ubuntu:24.04

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        openmpi-bin libopenmpi-dev python3 python3-mpi4py \
        openssh-server openssh-client iproute2 iputils-ping \
    && rm -rf /var/lib/apt/lists/*

# mpirun starts the remote ranks over ssh. Every container gets the same
# throwaway key, so they trust each other. Lab use only.
RUN mkdir -p /run/sshd /root/.ssh \
    && ssh-keygen -q -t ed25519 -N "" -f /root/.ssh/id_ed25519 \
    && cp /root/.ssh/id_ed25519.pub /root/.ssh/authorized_keys \
    && printf 'Host *\n  StrictHostKeyChecking no\n  UserKnownHostsFile /dev/null\n  LogLevel ERROR\n' > /root/.ssh/config \
    && chmod 600 /root/.ssh/*

# OpenMPI refuses to run as root unless told it's fine.
ENV OMPI_ALLOW_RUN_AS_ROOT=1 OMPI_ALLOW_RUN_AS_ROOT_CONFIRM=1

WORKDIR /lab
CMD ["/usr/sbin/sshd", "-D"]
