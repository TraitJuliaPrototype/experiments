#!/bin/bash
# X-2: the methods against the proposed declarations, in two sessions (README.md). On a compute node:
#     tools-local/onnode.sh -c 8 -t 2:00:00 -- bash experiments/implementation/ft-audit/run_decl.sh <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1
export JULIA_DEPOT_PATH=$R/wt/ftaudit-depot:$R/.julia-depot JULIA_PKG_OFFLINE=true
J=${JULIA:-$R/wt/ft3-julia/julia}
tag=$1
s=$(date +%s)
nice -n 10 $J --startup-file=no --project="$R/forks/env_forks" "$H/declcount.jl" "forks-$tag" Tables CSV DataFrames PooledArrays InlineStrings > "$H/logs/decl-forks-$tag.log" 2>&1
echo "forks exit $? $(( $(date +%s) - s )) s"; s=$(date +%s)
nice -n 10 $J --startup-file=no --project="$R/experiments/implementation/w134/env_demo" "$H/declcount.jl" "demo-$tag" \
    TraitTables TraitCSV TraitMakie TraitDifferentialEquations CairoMakie Distributions Interpolations IntervalArithmetic OffsetArrays \
    StaticArrays StatsBase Unitful PlainODE PlainPlots PlainTables > "$H/logs/decl-demo-$tag.log" 2>&1
echo "demo exit $? $(( $(date +%s) - s )) s"
