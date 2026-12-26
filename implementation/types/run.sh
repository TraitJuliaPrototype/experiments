#!/bin/bash
# Run a probe with the design's Julia (wt/memr-juliab) and the library (TraitWorld, unified):
#     run.sh <file.jl> [args]           (on a compute node: tools-local/onnode.sh -c 4 -t 0:20:00 -- bash <this> <file.jl>)
# V=1 runs plain Julia v1.13.2 (julia-vanilla) with no library instead.
R=/p/projects/coen/julia-trait-bound
source $R/env.sh > /dev/null 2>&1
ulimit -c 0
export JULIA_PKG_OFFLINE=true
export JULIA_DEPOT_PATH=/p/tmp/$USER/tw/types/depot:$R/.julia-depot:
if [ "${V:-0}" = 1 ]; then
  exec $R/julia-vanilla/julia --startup-file=no "$@"
fi
exec $R/wt/memr-juliab/julia --startup-file=no --project=$R/TraitWorld "$@"
