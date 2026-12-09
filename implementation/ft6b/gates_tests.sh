#!/bin/bash
# FT-6b: every gate in force and every stage gate on the FT-6b trees, then the library's test files (on a compute node)
#     tools-local/onnode.sh -c 8 -t 2:00:00 -- bash experiments/implementation/ft6b/gates_tests.sh <label> [pattern]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
echo "# FT-6b gates $label $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/ft3-julia log -1 --format=%h) tw $(git -C $R/wt/ft3-tw log -1 --format=%h)" > "$H/logs/gates-$label.log"
LIB=wt/ft3-tw bash "$R/experiments/implementation/gates/run_all.sh" wt/ft3-julia ${2:+"$2"} >> "$H/logs/gates-$label.log" 2>&1
echo "# run_all exit $?  $(date -Is)" >> "$H/logs/gates-$label.log"
[ -n "${2:-}" ] && exit 0
echo "# FT-6b library tests $label $(date -Is)" > "$H/logs/libtests-$label.log"
"$R/wt/ft3-julia/julia" --startup-file=no --project="$R/wt/ft3-tw" "$R/experiments/implementation/ft3/libtests.jl" "$R/wt/ft3-tw" >> "$H/logs/libtests-$label.log" 2>&1
echo "# tests exit $?  $(date -Is)" >> "$H/logs/libtests-$label.log"
