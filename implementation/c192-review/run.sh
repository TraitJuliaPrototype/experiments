#!/bin/bash
# The review of stage c192: run a probe on julia trees, one after another, with the review's depot (wt/c192-review-depot)
# in front of the stage's (wt/c192-depot, read) and the workspace's. Log: logs/<probe>-<label>.log.
# PROJ names the project (default the workspace's TraitWorld; PROJ=none for no project).
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <probe.jl> <label>:<julia tree> [...]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
P=$1; shift
export JULIA_DEPOT_PATH=$R/wt/c192-review-depot:$R/wt/c192-depot:$R/.julia-depot:
case "${PROJ:-TraitWorld}" in
  none) proj="" ;; TraitWorld) proj="--project=$R/TraitWorld" ;; *) proj="--project=$PROJ" ;;
esac
for lt in "$@"; do
  label=${lt%%:*}; JT=${lt#*:}
  L=$H/logs/$(basename $P .jl)-$label.log
  echo "# $(basename $P) $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h)" > $L
  t0=$(date +%s)
  nice -n 10 timeout ${TMO:-900} $R/$JT/julia -t1 --startup-file=no $proj $H/$P >> $L 2>&1
  echo "exit $? ($(( $(date +%s) - t0 )) s)" >> $L
  tail -n 2 $L
done
