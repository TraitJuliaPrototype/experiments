#!/bin/bash
# m510's fuzz of memberships that come and go, on this directory's trees: fuzz.sh <first> <last> <steps> <build>...   Log: logs/m510fuzz-<build>.log
source "$(dirname "$0")/env.sh"; F=$1 LA=$2 N=$3; shift 3; P=$R/wt/m510r-exp/implementation/m510-review
for b in "$@"; do use $b; o=$H/logs/m510fuzz-$b.log; echo "# fuzz.jl seeds $F to $LA, $N steps | $(head_ $b)" > $o; $J --startup-file=no -e 'using TraitWorld' >> $o 2>&1; export J P DEP N
  seq $F $LA | xargs -P ${SLURM_CPUS_PER_TASK:-8} -I{} bash -c 'timeout -k 5 600 $J --startup-file=no $P/fuzz.jl {} $N > $DEP/out/fz-{} 2>&1 || echo "seed {} exit CRASH WRONG" >> $DEP/out/fz-{}'
  for i in $(seq $F $LA); do head -c 3000 $DEP/out/fz-$i | cut -c1-400; echo; tail -1 $DEP/out/fz-$i | cut -c1-300; done >> $o
  echo "# seeds right $(grep -aE '^seed.* right$' $o | sort -u | wc -l), wrong $(grep -aE '^seed.*WRONG$' $o | sort -u | wc -l), internal errors $(grep -ac 'Internal error' $o)" >> $o; done
