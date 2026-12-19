#!/bin/bash
# W-194 review (item 2): ode_named.jl on the fix and on next, with the closed build's report. The packages' images are
# read from the stage's depots of the four builds (wt/w194-depot-mbuilds, -next), stacked under the review's own.
#     tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true JULIA_CLOSED_BUILD_REPORT=1
P=$R/experiments/implementation/w156/env_demo
for t in "fix wt/w194-julia wt/w194-depot-mbuilds" "next julia-next wt/w194-depot-mbuilds-next"; do
  set -- $t
  L=$H/logs/ode_named-$1.log
  echo "# ode_named $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $2 $(git -C $R/$2 log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) TDE $(git -C $R/TraitDifferentialEquations log -1 --format=%h)" > $L
  JULIA_DEPOT_PATH=$R/wt/w194-review-depot/ode-$1:$R/$3:$R/.julia-depot: nice -n 10 timeout -s KILL 1200 \
    $R/$2/julia -t 1 --startup-file=no --trim=safe --experimental --project=$P $H/ode_named.jl >> $L 2>&1
  echo "exit $?" >> $L
  grep -E "^(QUEUE|ode_named|closed build:|exit|the verifier)|^  instances|^Error #" $L | cut -c1-200
done
