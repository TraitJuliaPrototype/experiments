#!/bin/bash
# W-195a review, round 2: the record oracle on p_missed.jl (next); then the restart steps 3 (a clean run) and, after the
# job of step 1 (restart.sh 1, a job of 1 minute) and step 2 (restart.sh 2), step 4 with julia-vanilla's heads.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:30:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
O=$H/../../tools/oracles; L=$H/logs; NX=$R/julia-next/julia
rm -f $L/missed.rec $L/missed.shadow
{ echo "# p_missed next $(date -Is) $(hostname)"; cd $L && JULIA_DEPOT_PATH=$R/wt/w195a-review-depot/next:$R/.julia-depot: JULIA_RECORD_SESSION=1 \
    JULIA_RECORD_SHADOW=$L/missed.shadow ORACLE_RECORD_LOG=$L/missed.rec bash $O/lim.sh 300 8 -- nice -n 10 $NX -t1 --startup-file=no $O/session.jl missed script $H/p_missed.jl; echo "exit $?"
  echo "I1 lines at Main: $(awk -F'\t' '$1=="record-a" && $3=="I1" && $5 ~ /Main\./' $L/missed.rec | wc -l)"
  awk -F'\t' '$1=="record-a" && $3=="I1" && $5 ~ /Main\./' $L/missed.rec | cut -c1-300; } > $L/missed.log 2>&1
cat $L/missed.log | cut -c1-300
# the restart: steps 2, 3, 4 (step 1 ran in a job of 1 minute before this one)
for s in 2 3 4; do echo "## restart step $s $(date -Is)"; bash $H/restart.sh $s 2>&1 | tail -3; done
echo "## step 2 (after the preemption) against step 3 (clean): verdicts"; cat $L/rr-restart/verdicts.txt $L/rr-clean/verdicts.txt
echo "## record.fails equal: $(cmp -s <(sort $L/rr-restart/record.fails) <(sort $L/rr-clean/record.fails) && echo yes || echo no); counts equal: $(cmp -s $L/rr-restart/record.counts $L/rr-clean/record.counts && echo yes || echo no)"
diff <(sort $L/rr-restart/record.fails) <(sort $L/rr-clean/record.fails) | head -5
echo "## after step 4 (julia-vanilla, the record oracle done already): heads and verdict"; cat $L/rr-restart/heads.txt; head -12 $L/rr-restart/summary.md | grep -E "^Heads|record"
