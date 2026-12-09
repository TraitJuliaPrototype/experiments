#!/bin/bash
# FT-6b: build wt/ft3-julia, then the first checks: the library's basetraits tests, n70 (gate 8 times, closures and
# barrier 8 times each), and one traced closures run. On a compute node:
#     tools-local/onnode.sh -c 32 -t 2:00:00 -- bash experiments/implementation/ft6b/build1.sh <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
cd "$R" && tools-local/build.sh wt/ft3-julia > /dev/null 2>&1; tail -1 wt/ft3-julia/tw-build.log
grep -q "BUILD EXIT 0" wt/ft3-julia/tw-build.log || exit 1
export JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0 JULIA_DEPOT_PATH=$R/wt/ft3-depot:$TW_ROOT/.julia-depot:
log=$H/logs/basetraits-$label.log
echo "# basetraits $label $(date -Is) julia $(git -C wt/ft3-julia log -1 --format=%h) tw $(git -C wt/ft3-tw log -1 --format=%h)" > $log
nice wt/ft3-julia/julia --startup-file=no --project=wt/ft3-tw -e 'using Test, TraitWorld; include("wt/ft3-tw/test/basetraits.jl")' >> $log 2>&1
echo "# exit $?" >> $log; tail -5 $log
unset JULIA_DEPOT_PATH
bash $H/n70repeat.sh $label gate 8 > /dev/null; bash $H/n70repeat.sh $label closures 8 > /dev/null; bash $H/n70repeat.sh $label barrier 8 > /dev/null
grep "^gate\|^case\|^  [0-9]" $H/logs/n70-$label.log
