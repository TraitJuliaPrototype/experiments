#!/bin/bash
# FT-S3: gate n92b four times on the stage's trees and four times on the heads (is its two-thread failure the stage's?)
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
L=$H/logs/n92b-repeat-$1.log; : > $L
for k in 1 2 3 4; do
  for st in fts3 heads; do
    case $st in fts3) J=$W/wt/fts3-julia/julia; LIB=$W/wt/fts3-tw; DEP=$W/wt/fts3-depot ;; heads) J=$W/julia-next/julia; LIB=$W/TraitWorld; DEP=$W/wt/fts3-depot-heads ;; esac
    out=$(JULIA_DEPOT_PATH=$DEP:$W/.julia-depot: nice -n 10 $J --startup-file=no --project=$LIB $R/experiments/implementation/gates/n92b_member_generator_yield.jl 2>&1); rc=$?
    echo "run $k $st exit $rc: $(echo "$out" | grep -E 'wrong|OK' | head -3 | tr '\n' ' ' | cut -c1-300)" >> $L
  done
done
cat $L
