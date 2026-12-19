#!/bin/bash
# The review of stage c192, r6: r6_readtable.jl on julia trees in the demo environment (the stage's scan depots read).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:20:00 -- bash <this> <label>:<julia tree> [...]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
export JULIA_DEPOT_PATH=$R/wt/c192-review-depot:$R/wt/c192-depot-scan:$R/wt/c192-depot-scan-next:$R/.julia-depot:
P=$R/experiments/implementation/w156/env_demo; A=$R/experiments/implementation/w135/apps
D=$(mktemp -d)
for lt in "$@"; do
  l=${lt%%:*}; T=$R/${lt#*:}
  L=$H/logs/r6-$l.log
  echo "# r6 $l $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${lt#*:} $(git -C $T log -1 --format=%h)" > $L
  s=$(date +%s)
  (cd $D && nice -n 10 timeout 900 $T/julia -t1 --startup-file=no --project=$P $H/r6_readtable.jl $A/table.jl) >> $L 2>&1
  echo "exit $? ($(( $(date +%s) - s )) s)" >> $L
  tail -n 2 $L
done
rm -rf $D
