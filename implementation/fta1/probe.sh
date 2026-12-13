#!/bin/bash
# FT-A1: run a probe on the stage's trees, each argument set in a fresh process:
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <probe.jl> <label> [args, ...]
# JT (default wt/fta1-julia), LIB (default wt/fta1-tw), DEPOT (default wt/fta1-depot), MOVE1 (JULIA_MEMBERSHIP_MOVE1, unset:
# the build's default). Each further argument is one run's ARGS, split at spaces ("default sub" "strict direct").
R=$(cd "$(dirname "$0")/../../.." && pwd); H=$R/experiments/implementation/fta1; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1
P=$1; label=$2; shift 2
JT=${JT:-wt/fta1-julia}; LIB=${LIB:-wt/fta1-tw}
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/fta1-depot}:$R/.julia-depot:
[ -n "$MOVE1" ] && export JULIA_MEMBERSHIP_MOVE1=$MOVE1
L=$H/logs/$(basename $P .jl)-$label.log
echo "# $(basename $P) $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty) TraitWorld $(git -C $R/$LIB log -1 --format=%h)$(git -C $R/$LIB diff --quiet || echo +dirty) MOVE1=${MOVE1:-default}" > $L
[ $# = 0 ] && set -- ""
for a in "$@"; do
  echo "=== run: $a" >> $L
  nice -n 10 $R/$JT/julia --startup-file=no --project=$R/$LIB $P $a >> $L 2>&1
  echo "exit $?" >> $L
done
cat $L
