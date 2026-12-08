#!/bin/bash
# E-566: classify.jl for each program; logs/sites-<name>.tsv and logs/classify.log
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); source "$R/env.sh" > /dev/null 2>&1
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0
{ for p in csvdf city_report; do
    "$R/julia-next/julia" --startup-file=no --project="$R/forks/env_forks" "$H/classify.jl" "$H/prog/$p.jl" $p "$H/logs/sites-$p.tsv" 2>&1 | tail -5
  done; } > "$H/logs/classify.log" 2>&1
cat "$H/logs/classify.log"
