#!/bin/bash
# widen.jl: logs/widen-<label>.log     tools-local/onnode.sh -c 8 -m 64G -t 1:00:00 -- <this> <label> [option.jl]
source "$(dirname "$0")/common.sh"; F=${2:-$R/wt/opt-julia/base/option.jl}
JULIA_NUM_PRECOMPILE_TASKS=8 $J -e 'using TraitMakie, TraitCSV, TraitDifferentialEquations' > $U/pre9.log 2>&1; { header; echo "definitions: $(git -C $R/wt/opt-julia log --oneline -1 -- $F) $(md5sum < $F | cut -c1-8)"; $J $D/widen.jl $F $3; } > $L/widen-$1.log 2>&1
