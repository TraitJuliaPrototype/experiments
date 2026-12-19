#!/bin/bash
# W-195a review: p_missed.jl under the record oracle's session on next (as round2.sh's first part, after its fix).
#     tools-local/onnode.sh -c 2 -m 8G -t 0:10:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
O=$H/../../tools/oracles; L=$H/logs; NX=$R/julia-next/julia
rm -f $L/missed.rec $L/missed.shadow
{ echo "# p_missed next $(date -Is) $(hostname)"; cd $L && JULIA_DEPOT_PATH=$R/wt/w195a-review-depot/next:$R/.julia-depot: JULIA_RECORD_SESSION=1 \
    JULIA_RECORD_SHADOW=$L/missed.shadow ORACLE_RECORD_LOG=$L/missed.rec bash $O/lim.sh 300 8 -- nice -n 10 $NX -t1 --startup-file=no $O/session.jl missed script $H/p_missed.jl; echo "exit $?"
  echo "I1 lines at Main: $(awk -F'\t' '$1=="record-a" && $3=="I1" && $5 ~ /Main\./' $L/missed.rec | wc -l)"
  awk -F'\t' '$1=="record-a" && $3=="I1" && $5 ~ /Main\./' $L/missed.rec | cut -c1-300; } > $L/missed.log 2>&1
cat $L/missed.log | cut -c1-400
