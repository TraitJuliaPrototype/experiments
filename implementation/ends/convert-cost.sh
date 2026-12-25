#!/bin/bash
# an ordinary method of `convert` with the five ports loaded, base and stage by turns, three rounds.   tools-local/onnode.sh -c 2 -m 20G -- convert-cost.sh
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/convert-cost.log; export TMPDIR=/p/projects/coen/julia-trait-bound/wt/ends-tmp
( for A in base stage; do source $H/common.sh; header; done
for i in 1 2 3; do for A in base stage; do ( source $H/common.sh; export JULIA_NUM_THREADS=1; W=$R/wt/ends-root/work; [ $A = base ] && W=$R/wt/ends-base-root/work
  perf stat -e instructions:u $JT/julia -t1 --startup-file=no --project=$W $H/convert-cost.jl 2>&1 | grep 'median\|instr' | tr -s ' ' | tr '\n' ' ' | sed "s/^/$i $A /"; echo ); done; done ) > $L; cat $L
