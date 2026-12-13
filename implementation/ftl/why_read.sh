#!/bin/bash
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
export JULIA_DEPOT_PATH=$W/wt/ftl-depot-cmp-b3:$W/.julia-depot:
for c in ${CUTS:-15 0 5 3 12 4 8}; do FTL_CUT=$c nice -n 10 $W/wt/ftl-load-julia/julia --startup-file=no --project=$H/../w134/env_demo $H/${WHY:-why_read.jl} 2>&1 | cut -c1-400; done
