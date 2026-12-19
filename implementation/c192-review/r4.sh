#!/bin/bash
# The review of stage c192, r4: a demonstrator program's build check (APP: ode, the default; table, report, plot), its
# codes listed (r4_codes.jl), on julia trees in turn, each label a run (a tree may run twice). Depots: the review's in front of the stage's scan depots (read).
# Logs: logs/r4-<app>-<label>.log, the lists logs/r4-<app>-<label>.codes.
#     tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash <this> <label>:<julia tree> [...]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
export JULIA_DEPOT_PATH=$R/wt/c192-review-depot:$R/wt/c192-depot-scan:$R/wt/c192-depot-scan-next:$R/.julia-depot:
P=$R/experiments/implementation/w156/env_demo; A=$R/experiments/implementation/w135/apps
D=$(mktemp -d); APP=${APP:-ode}
awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > "$D/t.csv"
CSV=$R/experiments/interfaces/App/data/sample.csv
case $APP in table) ARGS="$D/t.csv" ;; report) ARGS="$CSV $D/s.png" ;; plot) ARGS="$D/s.png" ;; *) ARGS="" ;; esac
for lt in "$@"; do
  l=${lt%%:*}; T=$R/${lt#*:}
  L=$H/logs/r4-$APP-$l.log
  echo "# r4 $l $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${lt#*:} $(git -C $T log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) TDE $(git -C $R/TraitDifferentialEquations log -1 --format=%h)" > $L
  s=$(date +%s)
  (cd $D && nice -n 10 timeout 1200 $T/julia -t1 --startup-file=no --project=$P $H/r4_codes.jl $H/logs/r4-$APP-$l.codes $A/$APP.jl $ARGS) >> $L 2>&1
  echo "exit $? ($(( $(date +%s) - s )) s)" >> $L
  tail -n 2 $L
done
rm -rf $D
