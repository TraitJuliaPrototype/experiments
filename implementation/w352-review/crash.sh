#!/bin/bash
# w352-review (E-714): threads.jl shared T=6 on one build until a process fails; its output kept. crash.sh <label> <tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; l=$1; L=$H/logs/crash-$l.log; DEP=$R/wt/w352r-depot/$l; echo "# crash $l $(date -Is) $(hostname)" > $L
for k in $(seq 8); do JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib timeout -k 5 60 $R/$2/julia -t 7 --startup-file=no $H/prog/threads.jl ${WAY:-shared} 6 25 > $DEP/crash.out 2>&1; rc=$?
  echo "$k: exit $rc $(grep '^threads' $DEP/crash.out | cut -c1-200)" >> $L; [ $rc != 0 ] && [ -z "${kept:-}" ] && { kept=1; grep -vE '^jl_|^ijl_|libuv' $DEP/crash.out | cut -c1-230 | head -70 >> $L; }; done
