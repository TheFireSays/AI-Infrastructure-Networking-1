#!/usr/bin/env bash
# Rehearses Course 1 module 6 lab Part 3 (3a on one machine, 3b in four
# containers with tc netem) in the codespace's dev container, with the
# commands a student types. The course's lab folder is copied into
# tests/c1m06/lab. Results: ci-results-c1m06.
set -uo pipefail
cd "$(dirname "$0")/lab"

sh_() { echo '```'; echo "\$ $*"; timeout 1500 bash -c "$*" 2>&1 | grep -v 'Running as user' | tail -${TAILN:-40}; echo "(exit ${PIPESTATUS[0]})"; echo '```'; echo; }
say() { echo "$1"; echo; }

say "# Course 1 module 6, Part 3, rehearsed in the dev container"
sh_ 'cat /etc/os-release | head -3; python3 --version; docker compose version; nproc'

say "## 3a"
sh_ 'python3 collectives.py fit data/allreduce-ring-4.txt --n 4'
sh_ 'sudo apt-get update -qq >/dev/null 2>&1; sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq openmpi-bin python3-mpi4py > /tmp/apt.log 2>&1; echo apt exit $?; tail -3 /tmp/apt.log; mpirun --version | head -1'
sh_ 'mpirun --allow-run-as-root --oversubscribe -np 4 /usr/bin/python3 mpibench.py | tee data/mine-local-4.txt'
sh_ 'python3 collectives.py fit data/mine-local-4.txt --n 4 --show'

say "## 3b"
cd docker
sh_ 'docker compose up -d --build 2>&1 | tail -6; docker compose ps --format "{{.Name}} {{.State}}"'
TAILN=30 sh_ './run.sh bench auto'
sh_ 'docker compose exec -T node1 ompi_info --param btl tcp --level 9 | grep -i "eager_limit\\|rndv_eager"'
sh_ './run.sh shape 100us 1gbit'
TAILN=30 sh_ './run.sh bench ring'
TAILN=30 sh_ './run.sh bench rd'
TAILN=30 sh_ './run.sh bench rabenseifner'
TAILN=30 sh_ './run.sh alltoall'
TAILN=30 sh_ './run.sh bench auto'
sh_ './run.sh unshape'
sh_ 'cd .. && python3 collectives.py fit data/mine-allreduce-ring-4.txt --n 4 --show'
sh_ 'cd .. && python3 collectives.py fit data/mine-allreduce-rd-4.txt --n 4 --algo recursive-doubling'
sh_ 'cd .. && python3 collectives.py fit data/mine-allreduce-rabenseifner-4.txt --n 4 --algo rabenseifner'
sh_ 'cd .. && python3 collectives.py fit data/mine-allreduce-auto-4.txt --n 4'
sh_ 'cd .. && python3 collectives.py fit data/mine-allreduce-auto-shaped-4.txt --n 4 --show'

say "## Breaks"
sh_ './run.sh shape 1ms 1gbit'
TAILN=30 sh_ 'MAX=1MiB ./run.sh bench ring'
sh_ 'cd .. && python3 collectives.py fit data/mine-allreduce-ring-4.txt --n 4'
TAILN=30 sh_ 'MAX=1MiB ./run.sh bench rd'
sh_ 'cd .. && python3 collectives.py fit data/mine-allreduce-rd-4.txt --n 4 --algo recursive-doubling'
sh_ './run.sh shape 100us 100mbit'
TAILN=30 sh_ 'MAX=1MiB ./run.sh alltoall'
TAILN=30 sh_ 'MAX=1MiB ./run.sh bench ring'
sh_ './run.sh unshape; head -2 ../data/mine-allreduce-ring-4.txt'
sh_ 'docker compose down 2>&1 | tail -2'
say "## data files"
sh_ 'ls -l ../data; head -5 ../data/mine-allreduce-auto-4.txt'
