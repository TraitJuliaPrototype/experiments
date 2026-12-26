#!/bin/bash
# askbench.jl by ways, one process after another on one node: logs/askbench.log       tools-local/onnode.sh -c 4 -m 40G -t 1:00:00 -- bash <this>
source "$(dirname "$0")/common.sh"; o=$AH/logs/askbench.log; T=$(mktemp -d); JULIA_NUM_PRECOMPILE_TASKS=4 $J --project=$ROOT/work -e 'using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations' > $T/pre 2>&1
{ header; for m in ${MODS:-TableCore Backend}; do for w in ${WAYS:-x c s sc sck 1 1c 1ck}; do $J --project=$ROOT/work $AH/askbench.jl $m $w 2>&1 | grep -a "^BENCH\|ERROR\|codes"; done; done; } | tee $o
