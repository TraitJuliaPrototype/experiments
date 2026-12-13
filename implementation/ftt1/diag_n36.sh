#!/bin/bash
# n36's instances outside the deep class with their culprits (w167/lib_static.jl, QUIET=0), the definition hook's path
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
export JULIA_DEPOT_PATH=$W/wt/ftt1-depot-amb:$W/.julia-depot:
QUIET=0 nice -n 10 $W/wt/ftt1-julia/julia --startup-file=no --project=$W/wt/ftt1-tw $R/experiments/implementation/w167/lib_static.jl > $H/logs/diag_n36-$1.log 2>&1
grep -n -A12 "_edit_keys" $H/logs/diag_n36-$1.log | head -60
