#!/bin/bash
# (review) E-596's probe over every row of the must-refuse corpus, the design's rule (FTA3_CONSTFRAME=1)
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
export FTA3_CONSTFRAME=${FTA3_CONSTFRAME:-1}
J=${J_FTA3:-$W/wt/fta3-julia/julia}
export JULIA_DEPOT_PATH=$W/wt/fta3-review-depot:$W/wt/fta3-depot:$W/.julia-depot:
nice -n 10 $J -t1 --startup-file=no --project=$H/env $H/probe.jl rows $(cat $H/logs/all-row-ids.txt) > $H/logs/probe-allrows-$1.log 2>&1
echo "exit $? $(tail -1 $H/logs/probe-allrows-$1.log)"
