#!/bin/bash
# widen.jl on the trees before this stage: logs/widen-<label>.log     tools-local/onnode.sh -c 8 -m 64G -t 1:00:00 -- <this> <label> <definitions.jl>
H=$(cd "$(dirname "$0")" && pwd); export JULIA_NUM_PRECOMPILE_TASKS=8 TW_ROOT=/p/projects/coen/julia-trait-bound; bash $H/ref.sh $H/widen.jl $2 $3 > $H/../logs/widen-$1.log 2>&1
