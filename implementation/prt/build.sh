#!/bin/bash
# the pairs that pass the check, built in P programs side by side, run, and compared: build.sh <out with passes.txt>   tools-local/onnode.sh -c 16 -m 80G -t 2:00:00 -- bash <this> <out>
source /p/projects/coen/julia-trait-bound/wt/prt-exp/implementation/prt/env.sh
OUT=$(realpath -m $1); P=${P:-4}
for p in $(seq 0 $((P-1))); do $J --startup-file=no --project=$WORK $PH/build.jl $OUT prog$p $OUT/passes.txt $p $P > $OUT/build$p.log 2>&1 & done; wait
{ head_of; grep -h "^BUILT\|^exit\|^SAME\|^PIPE\|^TERMINAL\|^BUILD REFUSED" $OUT/build[0-9].log; for p in $(seq 0 $((P-1))); do sed -n '/^== /,/^SAME/p' $OUT/build$p.log | grep -v ^SAME; done; } > $OUT/compare.log
