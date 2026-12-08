#!/bin/bash
# W-191: callers.jl on a node (the images are current).  callers.sh <prog> <pattern> [n] -> logs/callers-<prog>.log
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); source "$R/env.sh" > /dev/null 2>&1
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0
"$R/julia-next/julia" --startup-file=no --project="$R/forks/env_forks" "$H/callers.jl" "$H/prog/$1.jl" "$1" "$2" ${3:-12} > "$H/logs/callers-$1.log" 2>&1
cat "$H/logs/callers-$1.log" | cut -c1-260
