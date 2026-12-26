#!/bin/bash
R=/p/projects/coen/julia-trait-bound; E=$R/wt/engjudge-tmp
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TMPDIR=$E/tmp JULIA_SESSION_STORE=0
export JULIA_DEPOT_PATH=$E/depot/plain:$R/wt/price-depot/plain:$R/wt/arch-depot/dossier-plain:$R/wt/ux1-depot-plain:$R/.julia-depot:
{ echo "$(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), plain julia $($R/julia-vanilla/julia --version)"
  timeout 1500 $R/julia-vanilla/julia --startup-file=no --project=$R/wt/ux1-root/work-plain $E/census-rows.jl CSV,DataFrames,CairoMakie,OrdinaryDiffEqTsit5; } > $E/logs/census-rows.log 2>&1
