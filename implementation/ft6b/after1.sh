#!/bin/bash
# FT-6b: the checks after a build of wt/ft3-julia (README): FT-6's probe programs trimmed (show_default for C-178,
# atexit for the hooks, errmsg and caught_typed for C-177's base line), the ODE program trimmed (C-181), one traced
# closures run of gate n70 (C-179's diagnosis, JULIA_MEMBER_TRACE), the staged gate n88.
#     tools-local/onnode.sh -c 8 -t 2:00:00 -- bash experiments/implementation/ft6b/after1.sh <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0
cd "$R"
bash $H/probes.sh $label show_default atexit errmsg caught_typed > /dev/null 2>&1; grep -v "^#" $H/logs/probe-$label.log | head -20
bash $H/m-builds.sh $label ode table > /dev/null 2>&1; tail -4 $H/logs/m-builds-$label.log
bash $H/staged_gates.sh $label
# one traced run of the closures case at 3 threads (n70repeat.jl's source), its trace kept
JULIA_MEMBER_TRACE=1 nice wt/ft3-julia/julia --startup-file=no "$H/n70repeat.jl" closures 2 > $H/logs/n70-trace-$label.log 2>&1
grep -c "\[member\]" $H/logs/n70-trace-$label.log; grep "^run\|^case" $H/logs/n70-trace-$label.log
