#!/bin/bash
# m305 review, the recheck of W-196's fix of F5 (julia m305 fe608c8e02): Julia's static check of GC roots over gf.c
# and gc-stock.c (and next as the control); the stage's probe table (11 cases, its oracle) and gate n122, run from a
# detached worktree of experiments m305 e43582b6 (wt/m305-recheck-exp), with the review's depot. Logs: logs/recheck/.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:40:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
L=$H/logs/recheck; mkdir -p $L; S=$R/experiments/implementation/w163; E=$R/wt/m305-recheck-exp/implementation
for t in wt/m305-julia julia-next; do
  echo "# sagc $t $(git -C $R/$t log -1 --format=%h) $(date -Is) $(hostname)"
  bash $S/sagc.sh $R/julia-next $R/$t $L/sagc-$(basename $t).log gf.c gc-stock.c; echo "exit $?"
done
echo "# probes, experiments $(git -C $R/wt/m305-recheck-exp log -1 --format=%h)"
DEPOT=wt/m305-review-depot/m305-julia bash $E/m305/probes.sh recheck wt/m305-julia > /dev/null 2>&1
cp $E/m305/logs/probes-recheck.log $E/m305/logs/probe-recheck-*.log $L/
grep -E "^[a-z_0-9]+: |^    (oracle|AGREE|DISAGREE)|^probes:" $L/probes-recheck.log | cut -c1-200
echo "# gate n122"
T=$R/wt/m305-julia
JULIA_DEPOT_PATH=$R/wt/m305-review-depot/m305-julia:$R/.julia-depot: nice -n 10 $T/julia --startup-file=no --project=$R/TraitWorld $E/gates/n122_member_queue_ends.jl > $L/gate-n122.log 2>&1; echo "exit $?" >> $L/gate-n122.log
cat $L/gate-n122.log
