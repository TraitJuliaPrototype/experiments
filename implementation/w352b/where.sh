#!/bin/bash
# w352b: where the main task is while T tasks call a failed member (pass.jl <T>): gdb samples of the main thread. where.sh <label> <tree> <T> <samples>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; L=$H/logs/where-$1-T$3.log; DEP=$R/wt/w352b-depot/$1; O=$(mktemp)
JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib $R/$2/julia -t $(($3+1)) --startup-file=no $H/../w352-review/prog/${PROG:-pass}.jl ${ARGS:-$3 100000} > $O 2>&1 & P=$!
sleep 15; echo "# where $(date -Is) $(hostname) $2 T=$3: $(grep -c block $O) blocks in about 14 s; last: $(tail -1 $O | cut -c1-100)" > $L
for s in $(seq $4); do gdb -p $P -batch -ex 'thread apply 1 bt 12' 2>/dev/null | grep -aE '^#' | sed -E 's/ \(.*\) at .*\// at /; s/0x[0-9a-f]+ in //' | cut -c1-90 | tr '\n' '|' >> $L; echo >> $L; sleep 0.05; done; echo "# blocks at the end $(grep -c block $O)" >> $L; kill -9 $P; rm -f $O
