#!/bin/bash
# FT-6b, C-179: build wt/ft3-julia (branch ft6b-trace, a temporary trace) and run the closures case once with
# JULIA_MEMBER_TRACE=1 at 3 threads (diag/gate_closures2.jl). On a compute node:
#     tools-local/onnode.sh -c 32 -t 1:00:00 -- bash experiments/implementation/ft6b/n70trace.sh <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
cd "$R" && tools-local/build.sh wt/ft3-julia > /dev/null 2>&1; tail -1 wt/ft3-julia/tw-build.log
grep -q "BUILD EXIT 0" wt/ft3-julia/tw-build.log || exit 1
JULIA_MEMBER_TRACE=1 timeout 120 $R/wt/ft3-julia/julia --startup-file=no -t 3 --project=$R/experiments/implementation $H/diag/gate_closures2.jl > $H/logs/n70-trace-$label.log 2>&1
grep -v "^\[mtr\]" $H/logs/n70-trace-$label.log | head -12
