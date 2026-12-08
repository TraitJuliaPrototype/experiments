#!/bin/bash
# W-191: run a probe in the forks' environment (images first).  probe.sh <probe.jl> -> logs/probe-<name>.log
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); source "$R/env.sh" > /dev/null 2>&1
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true JULIA_NUM_PRECOMPILE_TASKS=8 JULIA_SESSION_STORE=0
n=$(basename "$1" .jl)
{ "$R/julia-next/julia" --startup-file=no --project="$R/forks/env_forks" -e 'using Pkg; Pkg.precompile()' 2>&1 | tail -2
  "$R/julia-next/julia" --startup-file=no --project="$R/forks/env_forks" "$1" 2>&1; } > "$H/logs/probe-$n.log"
cat "$H/logs/probe-$n.log"
