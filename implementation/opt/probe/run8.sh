#!/bin/bash
# ports.jl: logs/ports.log     tools-local/onnode.sh -c 8 -m 48G -t 30:00 -- <this>
source "$(dirname "$0")/common.sh"; JULIA_NUM_PRECOMPILE_TASKS=8 $J -e 'using TraitMakie, TraitCSV' > $U/pre8.log 2>&1; { header; $J $D/ports.jl; } > $L/ports.log 2>&1
