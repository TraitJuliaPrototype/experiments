#!/bin/bash
# m305 review (E-629): Julia's static check of GC roots (../w163/sagc.sh, the clang analyzer with the GC checker) over
# the runtime C files the fix changes (gf.c, gc-stock.c; gc-mmtk.c is not the stock collector and sagc.sh skips it), on
# the fix (wt/m305-julia, 46468e4086) and on next (julia-next, b56b254372) as the control; then the globals' roots
# (../w163/roots.sh) on the fix. The tool tree is julia-next (the analyzer's dependencies installed there).
#     tools-local/onnode.sh -c 2 -m 8G -t 0:30:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
S=$R/experiments/implementation/w163
for t in wt/m305-julia julia-next; do
  l=$(basename $t)
  echo "# sagc $t $(git -C $R/$t log -1 --format=%h) $(date -Is) $(hostname)"
  bash $S/sagc.sh $R/julia-next $R/$t $H/logs/sagc-$l.log gf.c gc-stock.c
  echo "exit $?"
  tail -4 $H/logs/sagc-$l.log
done
echo "# roots.sh wt/m305-julia"
bash $S/roots.sh $R/wt/m305-julia 2>&1 | grep -E "member_chain|member_check_tasks|NOT IN" | tee $H/logs/roots-m305.log
