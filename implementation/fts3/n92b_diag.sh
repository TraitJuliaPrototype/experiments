#!/bin/bash
# FT-S3: gate n92b's "fail, 2 threads" child alone, 8 times on the stage's trees and 8 on the heads, with its full RESULT
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
L=$H/logs/n92b-diag-$1.log; : > $L
G=$R/experiments/implementation/gates/n92b_member_generator_yield.jl
# the child's source, taken from the gate
C=$(mktemp); julia_extract() { awk '/^const CHILD = raw"""/{f=1;next} /^"""/{f=0} f' $G > $C; }; julia_extract
for k in 1 2 3 4 5 6 7 8; do
  for st in fts3 heads; do
    case $st in fts3) J=$W/wt/fts3-julia/julia; LIB=$W/wt/fts3-tw; DEP=$W/wt/fts3-depot ;; heads) J=$W/julia-next/julia; LIB=$W/TraitWorld; DEP=$W/wt/fts3-depot-heads ;; esac
    out=$(N92B_MODE=fail JULIA_NUM_GC_THREADS=1 JULIA_DEPOT_PATH=$DEP:$W/.julia-depot: timeout 100 nice -n 10 $J --startup-file=no -t 2,0 --project=$R/experiments/implementation $C 2>&1); rc=$?
    echo "run $k $st exit $rc: $(echo "$out" | grep -E 'RESULT|ERROR' | head -2 | cut -c1-600)" >> $L
  done
done
rm -f $C; cat $L
