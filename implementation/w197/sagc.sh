#!/bin/bash
# w197 (W-197, E-637): Julia's static check of GC roots (../w163/sagc.sh) over the runtime C files the stage changes
# (gf.c: jl_library_hooks, jl_member_failed_checks; module.c: the library's module; toplevel.c: its run at a module's
# end), on julia w197's source as it stands, with julia-next's analyzer (its dependencies installed there).
#     tools-local/onnode.sh -c 2 -m 8G -t 0:30:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
S=$R/experiments/implementation/w163; L=$H/logs/sagc-$1.log
echo "# sagc wt/w197-julia $(git -C $R/wt/w197-julia log -1 --format=%h)$(git -C $R/wt/w197-julia diff --quiet -- src || echo +src-edited) $(date -Is) $(hostname)"
bash $S/sagc.sh $R/julia-next $R/wt/w197-julia $L gf.c module.c toplevel.c
echo "exit $?"
tail -5 $L
