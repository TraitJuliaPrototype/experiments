#!/bin/bash
# Review of f294: the stage's gates n110, n111, n112 (the worktree wt/f294-exp: 07792e58, then 173b75a5) on a julia tree; log logs/gates-<label>.log
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label> <julia tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; JT=$2; G=$R/wt/f294-exp/implementation/gates
export JULIA_DEPOT_PATH=$R/wt/f294-review-depot:$R/wt/f294-depot:$R/.julia-depot:
L=$H/logs/gates-$label.log
echo "# gates $label $(date -Is) $(hostname) | julia $JT $(git -C $R/$JT log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) experiments $(git -C $R/wt/f294-exp log -1 --format=%h)" > $L
for g in n111_uncovered_lookup n112_covering_lookup n110_session_sites; do
  proj="--project=$R/experiments/implementation"; grep -q '^# project: TraitWorld' $G/$g.jl && proj="--project=$R/TraitWorld"
  echo "## $g" >> $L
  nice -n 10 $R/$JT/julia --startup-file=no $proj $G/$g.jl >> $L 2>&1 < /dev/null
  echo "exit $?" >> $L
done
grep -E "^## |^exit|OK|AssertionError" $L
