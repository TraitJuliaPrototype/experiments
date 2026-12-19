#!/bin/bash
# w197-review: Julia's static check of GC roots (../w163/sagc.sh) over gf.c, module.c and toplevel.c of julia w197's
# source as it stands (d5d6167518), with julia-next's analyzer; and over the same files of julia-next (fe608c8e02) as
# the control. Logs: logs/sagc-<tree>.log.
#     tools-local/onnode.sh -c 2 -m 8G -t 0:40:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
S=$R/experiments/implementation/w163
for t in wt/w197-julia julia-next; do
  n=$(basename $t); L=$H/logs/sagc-$n.log
  echo "# sagc $t $(git -C $R/$t log -1 --format=%h)$(git -C $R/$t diff --quiet -- src || echo +src-edited) $(date -Is) $(hostname)"
  bash $S/sagc.sh $R/julia-next $R/$t $L gf.c module.c toplevel.c
  echo "exit $?"; tail -4 $L
done
