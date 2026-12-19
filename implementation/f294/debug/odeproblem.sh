#!/bin/bash
# debug (f294): odeproblem.jl on a julia tree with a depot: bash limits.sh <julia tree> <depot> <label>
R=/p/projects/coen/julia-trait-bound; H=$(cd "$(dirname "$0")/.." && pwd)
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_DEPOT_PATH=$R/$2:$R/wt/f294-review-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
echo "# odeproblem $3 $(date -Is) $(hostname) julia $1 $(git -C $R/$1 log -1 --format=%h)"
nice -n 10 $R/$1/julia --startup-file=no --project=$H/../f294-review/env-demo $H/debug/odeproblem.jl 2>&1 | tail -8
