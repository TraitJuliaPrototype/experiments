#!/bin/bash
# roots.sh: what makes deep code stale when its validation is skipped, upstream's packages, both settings.   tools-local/onnode.sh -c 16 -m 80G -t 3:00:00 -- bash <this>
export A=on; source "$(dirname "$0")/common.sh"; L=$H/logs/roots.log; UP=$R/wt/price-tmp/work-up-lab; export JULIA_DEPOT_PATH=$R/wt/price-depot/price-lab-up:$R/wt/ux1-depot-plain:$R/.julia-depot:
{ header; for s in "" --compile-by-facts=all; do echo "== ${s:-product}"; $J $s --project=$UP -e 'using CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5' > /dev/null 2>&1; $J $s --project=$UP $H/roots.jl CSV,DataFrames,CairoMakie,OrdinaryDiffEqTsit5 2>&1; done; } > $L; grep "SUM\|ROOT\|ERROR" $L | cut -c1-220
