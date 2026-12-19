#!/bin/bash
# C-192 (E-616): ODECore's package check with the record's shadow log on (fta3b's shadow.jl, its case odecore), to recheck
# reader 4's two record-only lines (`parameters_at`, `parameter_values`, the review of stage fc1). JT names the julia
# tree (default wt/c192-julia; the base: JT=julia-next), DEPOT the depot (one per julia tree). TraitWorld unified
# 929d206 and the workspace's TraitDifferentialEquations (env-odecore). Logs: logs/shadow-odecore-<label>.log (the
# readers' lines) and logs/run-odecore-<label>.log (the run, the totals).
#     tools-local/onnode.sh -c 4 -m 48G -t 1:00:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; JT=${JT:-wt/c192-julia}; J=$R/$JT/julia
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/c192-depot-sh}:$R/.julia-depot:
export JULIA_RECORD_SHADOW=$H/logs/shadow-odecore-$label.log; : > $JULIA_RECORD_SHADOW
t0=$(date +%s)
nice -n 10 $J -t1 --startup-file=no --project=$H/env-odecore $H/../fta3b/shadow.jl odecore > $H/logs/run-odecore-$label.log 2>&1
echo "odecore $label: exit $? ($(( $(date +%s) - t0 )) s) $(grep -c . $JULIA_RECORD_SHADOW) shadow lines | julia $JT $(git -C $R/$JT log -1 --format=%h)"
grep -E "^reader 4" $H/logs/run-odecore-$label.log
grep -E "parameters_at|parameter_values" $JULIA_RECORD_SHADOW | grep "^reader4" | cut -f1-10
