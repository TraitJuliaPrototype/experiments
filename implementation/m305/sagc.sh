#!/bin/bash
# m305 (W-196, the review's F5): Julia's static check of GC roots (../w163/sagc.sh) over the runtime C files the fix
# changes (gf.c, gc-stock.c; gc-mmtk.c is not the stock collector, and sagc.sh skips it), on julia m305's source as it
# stands, with julia-next's analyzer (its dependencies installed there); then the globals' roots (../w163/roots.sh).
#     tools-local/onnode.sh -c 2 -m 8G -t 0:30:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
S=$R/experiments/implementation/w163; L=$H/logs/sagc-$1.log
echo "# sagc wt/m305-julia $(git -C $R/wt/m305-julia log -1 --format=%h)$(git -C $R/wt/m305-julia diff --quiet -- src || echo +src-edited) $(date -Is) $(hostname)"
bash $S/sagc.sh $R/julia-next $R/wt/m305-julia $L gf.c gc-stock.c
echo "exit $?"
tail -4 $L
bash $S/roots.sh $R/wt/m305-julia 2>&1 | grep -E "member_chain|member_check_tasks|NOT IN" | tee $H/logs/roots-$1.log
