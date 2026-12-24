#!/bin/bash
# the ports' types: check, build, compare: ports.sh <out> [cases.jl]   tools-local/onnode.sh -c 8 -m 48G -t 1:00:00 -- bash <this> <out>
source /p/projects/coen/julia-trait-bound/wt/prt-exp/implementation/prt/env.sh
OUT=$(realpath -m $1); mkdir -p $OUT; export CASES=${2:-ports.jl} PASSES=$OUT/passes.txt
{ head_of; $J --startup-file=no --project=$WORK $PH/check.jl; } > $OUT/check.log 2>&1
{ head_of; $J --startup-file=no --project=$WORK $PH/build.jl $OUT ports $OUT/passes.txt; } > $OUT/compare.log 2>&1
