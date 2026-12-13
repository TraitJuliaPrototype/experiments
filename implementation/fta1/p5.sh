#!/bin/bash
# FT-A1: probe P5 ((B)) under the move-1 modes.   tools-local/onnode.sh -c 4 -t 0:20:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
J=$R/${JT:-wt/fta1-julia}/julia; L=$H/logs/p5-$1.log
export JULIA_DEPOT_PATH=$R/wt/fta1-depot-p5:$R/.julia-depot:
echo "# p5 $1 $(date -Is) $(hostname) | julia $(git -C $(dirname $J) log -1 --format=%h)" > $L
nice $J --startup-file=no --project=$R/experiments/implementation -e 'push!(LOAD_PATH, ARGS[1]); using P5A, P5C, P5B' $H/probes/pkgs >> $L 2>&1
for m in 11 9 7 0; do JULIA_MEMBERSHIP_MOVE1=$m JULIA_MEMBERSHIP_SHADOW_LOG=1 nice $J --startup-file=no --project=$R/experiments/implementation $H/probes/p5.jl >> $L 2>&1; done
grep -E '^(P5|shadow)' $L
