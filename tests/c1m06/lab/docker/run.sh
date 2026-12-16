#!/usr/bin/env bash
# Lab 6, Part 3: shape the links, run the benchmark, save the result.
#
#   ./run.sh shape 100us 1gbit     # add delay and a rate limit on every node's eth0
#   ./run.sh unshape               # take them off
#   ./run.sh bench ring            # all-reduce forced to the ring algorithm
#   ./run.sh bench rd              # ... recursive doubling
#   ./run.sh bench rabenseifner    # ... Rabenseifner
#   ./run.sh bench auto            # let OpenMPI choose (-auto-shaped when shaped)
#   ./run.sh alltoall              # all-to-all
#
# Results go to ../data/mine-<what>-<n>.txt. Run from this folder after
# `docker compose up -d --build`.
set -euo pipefail

NODES=(node1 node2 node3 node4)
N=${#NODES[@]}
HOSTS=$(IFS=,; echo "${NODES[*]}")
MAX=${MAX:-4MiB}

# OpenMPI 4.1's numbers for coll_tuned_allreduce_algorithm
declare -A ALG=([rd]=3 [ring]=4 [segring]=5 [rabenseifner]=6)

# The four containers share your codespace's two CPUs, but each looks like a
# whole machine to OpenMPI, so by default every rank spins while it waits and
# they starve each other. mpi_yield_when_idle makes a waiting rank give up its CPU.
mpi() {
    docker compose exec -T node1 mpirun -np "$N" --host "$HOSTS" \
        --mca btl tcp,self --mca btl_tcp_if_include eth0 --mca oob_tcp_if_include eth0 \
        --mca mpi_yield_when_idle 1 \
        "$@"
}

# The first line of every result file says how the links were shaped when it
# was measured, so a file from an unshaped run can't pass for a shaped one.
links() {
    echo "# links: $(docker compose exec -T node1 tc qdisc show dev eth0 | grep -o 'netem.*' || echo 'not shaped')"
}

case "${1:-}" in
  shape)
    delay=${2:-100us}; rate=${3:-1gbit}
    for n in "${NODES[@]}"; do
        docker compose exec -T "$n" tc qdisc replace dev eth0 root netem delay "$delay" rate "$rate" limit 10000
        q=$(docker compose exec -T "$n" tc qdisc show dev eth0)
        echo "$n: $q"
        if [[ $q != *netem* ]]; then
            echo "error: $n has no netem on eth0, so the links aren't shaped. Check that tc ran inside the container." >&2
            exit 1
        fi
    done ;;
  unshape)
    for n in "${NODES[@]}"; do
        docker compose exec -T "$n" tc qdisc del dev eth0 root 2>/dev/null || true
    done
    echo "links back to normal" ;;
  bench)
    algo=${2:-auto}
    if [[ $algo == auto ]]; then
        # Two auto files: the unshaped baseline, and one under whatever shaping is on.
        name=auto; [[ $(links) == *netem* ]] && name=auto-shaped
        { links; mpi python3 /lab/mpibench.py --op allreduce --max "$MAX"; } | tee "../data/mine-allreduce-$name-$N.txt"
    else
        { links; mpi --mca coll_tuned_use_dynamic_rules 1 --mca coll_tuned_allreduce_algorithm "${ALG[$algo]}" \
            python3 /lab/mpibench.py --op allreduce --max "$MAX"; } | tee "../data/mine-allreduce-$algo-$N.txt"
    fi ;;
  alltoall)
    { links; mpi python3 /lab/mpibench.py --op alltoall --max "${MAX}"; } | tee "../data/mine-alltoall-$N.txt" ;;
  *)
    sed -n '2,13p' "$0"; exit 1 ;;
esac
