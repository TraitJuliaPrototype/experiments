#!/bin/bash
# f294 after its review: this branch's gates n110, n111, n112 on another julia tree (where the rule is wrong: julia-next,
# and wt/f294-julia-b, a build of the first rule 5ea522da68), each must fail there. Log: logs/gates-<label>.log
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label> <julia tree> <depot>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; JT=$2; G=$H/../gates
export JULIA_DEPOT_PATH=$R/$3:$R/.julia-depot:
L=$H/logs/gates-$label.log
echo "# gates $label $(date -Is) $(hostname) | julia $JT $(git -C $R/$JT log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) experiments $(git -C $H log -1 --format=%h)" > $L
for g in n110_session_sites n111_uncovered_lookup n112_covering_lookup; do
  proj="--project=$R/experiments/implementation"; grep -q '^# project: TraitWorld' $G/$g.jl && proj="--project=$R/TraitWorld"
  echo "## $g" >> $L
  nice -n 10 $R/$JT/julia --startup-file=no $proj $G/$g.jl >> $L 2>&1 < /dev/null
  echo "exit $?" >> $L
done
grep -E "^## |^exit|: OK|AssertionError" $L | cut -c1-200
