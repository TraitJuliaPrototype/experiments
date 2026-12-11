#!/bin/bash
# FT-6b: gate n70 (C-179) run N times on wt/ft3-julia, on a compute node (README). Appends to logs/n70-<label>.log.
#     tools-local/onnode.sh -c 4 -t 0:40:00 -- bash experiments/implementation/ft6b/n70repeat.sh <label> <mode> [N]
#     JT=<tree> runs another tree (default wt/ft3-julia)
#     <mode>: gate | closures | barrier | constant (n70repeat.jl)
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; mode=$2; N=${3:-8}
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0
log=$H/logs/n70-$label.log
echo "# n70 $label $mode N=$N $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/${JT:-wt/ft3-julia} log -1 --format=%h)$(git -C $R/${JT:-wt/ft3-julia} diff --quiet HEAD -- base src Compiler || echo +dirty)" >> "$log"
nice -n 10 "$R/${JT:-wt/ft3-julia}/julia" --startup-file=no "$H/n70repeat.jl" "$mode" "$N" >> "$log" 2>&1
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> "$log"
tail -12 "$log"
