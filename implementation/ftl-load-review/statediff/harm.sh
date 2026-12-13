#!/bin/bash
#     tools-local/onnode.sh -c 4 -t 0:15:00 -- bash <this> <label of the statediff run> [julia tree]
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound; E=$W/experiments/implementation
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
T=${2:-wt/ftl-load-julia}; J=$W/$T/julia
export JULIA_DEPOT_PATH=$W/wt/ftl-depot-cmp-b3:$W/.julia-depot:
O=$H/../logs/statediff-$1
FTL_CUT=0 nice -n 10 $J --startup-file=no --project=$E/w134/env_demo $H/harm.jl $O/ode-15-list.txt TraitDifferentialEquations > $O/ode-15-harm.txt 2>&1
cat $O/ode-15-harm.txt
