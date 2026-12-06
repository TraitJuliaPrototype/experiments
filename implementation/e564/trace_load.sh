#!/bin/bash
# E-564 (b): what the forks' imports compile on the head (--trace-compile with timing), product setting, one thread
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); source "$R/env.sh" > /dev/null 2>&1
J=${PATCHED:-$R/julia-next/julia}; export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true
cd "$R/forks"; nice -n 10 $J --startup-file=no --project=env_forks --trace-compile="$H/logs/trace-load${TAG:-}.jl" --trace-compile-timing -e 'using CSV, DataFrames, Statistics, Dates'
echo "$(grep -c '^#=\|^precompile' "$H/logs/trace-load${TAG:-}.jl") lines"
