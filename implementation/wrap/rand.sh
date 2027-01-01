#!/bin/bash
# probes/random.jl on an arm, many seeds side by side: logs/rand-<A>.log.     A=<arm> tools-local/onnode.sh -c 16 -m 60G -t 0:40:00 -- bash <this> [seeds] [programs a seed]
source "$(dirname "$0")/common.sh"; L=$H/logs/rand-$A.log; n=${1:-16}; p=${2:-40}; export J LIB H; $J --project=$LIB -e 'using TraitWorld'
{ header; seq 1 $n | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c '$J --project=$LIB $H/probes/random.jl {} '$p' 2>&1 | grep -v "^WARNING: method definition" | cut -c1-500' | sort; } > $L; cut -c1-300 $L | tail -${T:-40}
