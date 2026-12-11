#!/bin/bash
# FT-6b's merge: gates run one by one with their whole output (run_all keeps the last lines), on julia-next.
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash experiments/implementation/ft6b/gate_full.sh <label> <gate.jl>...
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; shift
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
for g in "$@"; do
  f=$R/experiments/implementation/gates/$g
  proj=$R/experiments/implementation; grep -q "^# project: TraitWorld" $f && proj=$R/TraitWorld
  echo "### $g $(date -Is) julia-next $(git -C $R/julia-next log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h)"
  nice -n 10 $R/julia-next/julia --startup-file=no --project=$proj $f 2>&1 | tail -c 20000
  echo "### exit ${PIPESTATUS[0]}"
done > $H/logs/gatefull-$label.log 2>&1
grep "^###" $H/logs/gatefull-$label.log
