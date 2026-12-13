#!/bin/bash
# GT-42: the walk's targets by owner (diag_walk_targets.jl), stage build.  tools-local/onnode.sh -c 4 -t 0:20:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
export JULIA_DEPOT_PATH=$W/wt/ftt1-depot-mftt1:$W/.julia-depot:
nice -n 10 $W/wt/ftt1-julia/julia --startup-file=no --project=$W/wt/ftt1-tw $H/diag_walk_targets.jl > $H/logs/diag_walk-$1.log 2>&1
tail -60 $H/logs/diag_walk-$1.log
