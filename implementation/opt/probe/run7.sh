#!/bin/bash
# plain.jl with upstream's DataFrames, CairoMakie, CSV on Julia 1.13.2: logs/plain.log      tools-local/onnode.sh -c 4 -m 24G -t 20:00 -- <this>
source "$(dirname "$0")/common.sh"; export JULIA_DEPOT_PATH=$U/depot-plain:$R/wt/ux1-depot-plain:$R/.julia-depot:
{ header; $R/julia-vanilla/julia --startup-file=no --project=$R/wt/ux1-root/work-plain $D/plain.jl; } > $L/plain.log 2>&1
