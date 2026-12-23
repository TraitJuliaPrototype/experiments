#!/bin/bash
# w352-review (E-714): where the main task is while two tasks call a failed member: gdb on `next`, pass.jl T=2
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; L=$H/logs/hang-next.log; DEP=$R/wt/w352r-depot/next
JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib $R/julia-next/julia -t 3 --startup-file=no $H/prog/pass.jl 2 40 > $DEP/hang.out 2>&1 & P=$!
sleep 20; echo "# hang $(date -Is) $(hostname) pass.jl T=2 on next, after 20 s; output so far: $(cat $DEP/hang.out | tail -1)" > $L
for s in 1 2 3; do gdb -p $P -batch -ex 'thread apply 1 bt 14' 2>/dev/null | grep -E '^#' | sed 's/ (.*) at / at /' | cut -c1-150 >> $L; echo "--" >> $L; sleep 3; done; kill -9 $P
