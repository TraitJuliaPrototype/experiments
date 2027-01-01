#!/bin/bash
#   tools-local/onnode.sh -c 4 -m 32G -t 20:00 -- <this>
source "$(dirname "$0")/common.sh"; X=$U/two; workdir $X; cd $X
{ header; $J --startup-file=no --project=. $H/${F:-join.jl} 2>&1 | head -30
echo "--- base julia $($R/wt/opt-julia/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)')"
JULIA_DEPOT_PATH=$U/depot-base:$R/.julia-depot: $R/wt/opt-julia/julia --startup-file=no --project=. $H/${F:-join.jl} 2>&1 | head -30; } > $L/${F%.jl}.log 2>&1; cat $L/${F%.jl}.log
