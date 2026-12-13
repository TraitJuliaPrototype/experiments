#!/bin/bash
# FT-A1: NetworkDynamics' subset (ndport/scripts/r3_nd_tests.jl) with env-nd on the stage's trees.
#     tools-local/onnode.sh -c 4 -t 1:30:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
export JULIA_DEPOT_PATH=$R/wt/fta1-depot:$R/.julia-depot:
L=$H/logs/ndsubset-$label.log
echo "# nd subset $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/fta1-julia log -1 --format=%h) TraitWorld $(git -C $R/wt/fta1-tw log -1 --format=%h) ndport $(git -C $R/ndport log -1 --format=%h)" > $L
nice -n 10 $R/wt/fta1-julia/julia --startup-file=no --threads=2 --project=$H/env-nd $R/ndport/scripts/r3_nd_tests.jl >> $L 2>&1
echo "exit $?" >> $L
grep -E "^(#|Test Summary|exit)|Pass|Fail|Error|Broken" $L | head -40
