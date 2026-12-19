#!/bin/bash
# debug (f294): debug/n74codes.jl on a julia tree with a depot: bash debug/n74codes.sh <julia tree> <depot> <label>
R=/p/projects/coen/julia-trait-bound; H=$(cd "$(dirname "$0")/.." && pwd)
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_DEPOT_PATH=$R/$2:$R/.julia-depot: JULIA_PKG_OFFLINE=true VERIFY=0 ODE_PLAIN=0
echo "# n74codes $3 $(date -Is) $(hostname) julia $1 $(git -C $R/$1 log -1 --format=%h)"
nice -n 10 $R/$1/julia --startup-file=no --project=$R/experiments/implementation/w156/env_demo $H/debug/n74codes.jl $R/experiments/implementation/w158/port/apps/ode_cb.jl $H/logs/debug-n74codes-$3.txt 2>&1 | tail -3
