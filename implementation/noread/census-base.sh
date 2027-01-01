#!/bin/bash
# the rows Base declares against upstream's packages (../own/census-base.jl): logs/census-base.log     tools-local/onnode.sh -c 4 -m 30G -t 1:00:00 -- bash <this>
R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
H=$(cd $(dirname $0) && pwd); T=/p/tmp/$USER/tw/noread/census; mkdir -p $T/depot $T/tmp $H/logs
export JULIA_PKG_OFFLINE=true TMPDIR=$T/tmp JULIA_SESSION_STORE=0 JULIA_LOAD_PATH="@:@stdlib"
export JULIA_DEPOT_PATH=$T/depot:$R/wt/price-depot/plain:$R/wt/arch-depot/dossier-plain:$R/wt/ux1-depot-plain:$R/.julia-depot:
{ echo "$(hostname), $(date -Is), rows of julia $(git -C $R/wt/noread-julia rev-parse --short=10 HEAD), packages on $($R/julia-vanilla/julia --version)"
  timeout 600 $R/wt/noread-julia/julia --startup-file=no $H/../own/census-base.jl dump $T/rows.txt
  timeout 2400 $R/julia-vanilla/julia --startup-file=no --project=$R/wt/ux1-root/work-plain $H/../own/census-base.jl $T/rows.txt CSV,DataFrames,CairoMakie,OrdinaryDiffEqTsit5; } > $H/logs/census-base.log 2>&1
