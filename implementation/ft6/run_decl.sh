#!/bin/bash
# FT-6: each declaration of Base's with its count (FT-0's tool, ../ft-audit/declcount.jl with FT_DECLARED=1: the
# signatures Base declares, read from the functions' TypeNames): the methods within, wider, disjoint, only throwing, per
# owner group, and those in no declared signature; two sessions, as X-2: the forks' (../ft3/env_forks) and the
# demonstrators' (env_demo), each with every standard library that loads. On a compute node:
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash experiments/implementation/ft6/run_decl.sh <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); A=$R/experiments/implementation/ft-audit
source "$R/env.sh" > /dev/null 2>&1
export JULIA_DEPOT_PATH=$R/wt/ft3-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0 FT_DECLARED=1 FT_DECL_OUT=$H/logs
J=$R/wt/ft3-julia/julia; tag=$1
s=$(date +%s)
nice -n 10 $J --startup-file=no --project="$R/experiments/implementation/ft3/env_forks" "$A/declcount.jl" "forks-$tag" Tables CSV DataFrames PooledArrays InlineStrings > "$H/logs/decl-forks-$tag.log" 2>&1
echo "forks exit $? $(( $(date +%s) - s )) s"; s=$(date +%s)
nice -n 10 $J --startup-file=no --project="$H/env_demo" "$A/declcount.jl" "demo-$tag" \
    TraitTables TraitCSV TraitMakie TraitDifferentialEquations CairoMakie Distributions Interpolations IntervalArithmetic OffsetArrays \
    StaticArrays StatsBase Unitful PlainODE PlainPlots PlainTables > "$H/logs/decl-demo-$tag.log" 2>&1
echo "demo exit $? $(( $(date +%s) - s )) s"
