#!/bin/bash
R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
H=$(cd $(dirname $0) && pwd); T=/p/tmp/$USER/tw/own/census; mkdir -p $T/depot $T/tmp $H/logs
export JULIA_PKG_OFFLINE=true TMPDIR=$T/tmp JULIA_SESSION_STORE=0
export JULIA_DEPOT_PATH=$T/depot:$R/wt/price-depot/plain:$R/wt/arch-depot/dossier-plain:$R/wt/ux1-depot-plain:$R/.julia-depot:
{ echo "$(hostname), $(date -Is), plain $($R/julia-vanilla/julia --version)"
  timeout 1500 $R/julia-vanilla/julia --startup-file=no --project=$R/wt/ux1-root/work-plain $H/census-args.jl CSV,DataFrames,CairoMakie,OrdinaryDiffEqTsit5; } > $H/logs/census-args.log 2>&1
