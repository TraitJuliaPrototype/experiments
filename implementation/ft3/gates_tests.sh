#!/bin/bash
# FT-3: every gate in force and every stage gate on the FT-3 trees, then the library's tests (on a compute node)
#     tools-local/onnode.sh -c 8 -t 2:00:00 -- bash experiments/implementation/ft3/gates_tests.sh <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1
source "$R/env.sh" > /dev/null 2>&1
echo "# FT-3 gates $label $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg) | ft3 $(git -C $R/wt/ft3-julia log -1 --format=%h) tw $(git -C $R/wt/ft3-tw log -1 --format=%h)" > "$H/logs/gates-$label.log"
LIB=wt/ft3-tw bash "$R/experiments/implementation/gates/run_all.sh" wt/ft3-julia >> "$H/logs/gates-$label.log" 2>&1
echo "# run_all exit $?  $(date -Is)" >> "$H/logs/gates-$label.log"
echo "# FT-3 library tests $label $(date -Is)" > "$H/logs/libtests-$label.log"
"$R/wt/ft3-julia/julia" --startup-file=no --project="$R/wt/ft3-tw" "$H/libtests.jl" "$R/wt/ft3-tw" >> "$H/logs/libtests-$label.log" 2>&1
echo "# tests exit $?  $(date -Is)" >> "$H/logs/libtests-$label.log"
