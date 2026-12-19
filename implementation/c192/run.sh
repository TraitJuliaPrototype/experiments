#!/bin/bash
# C-192: run a probe on a julia tree with the stage's own depot (wt/c192-depot) in front of the workspace's.
# Log: logs/<probe>-<label>.log. PROJ names the project (default the workspace's TraitWorld, unified 929d206; PROJ=stub
# for the stub library, PROJ=none for no project).
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label> <julia tree> <probe.jl> [args...]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; JT=$2; P=$3; shift 3
export JULIA_DEPOT_PATH=$R/wt/c192-depot:$R/.julia-depot:
L=$H/logs/$(basename $P .jl)-$label.log
case "${PROJ:-TraitWorld}" in
  none) proj="" ;; stub) proj="--project=$R/experiments/implementation" ;; TraitWorld) proj="--project=$R/TraitWorld" ;; *) proj="--project=$PROJ" ;;
esac
echo "# $(basename $P) $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) args $*" > $L
t0=$(date +%s)
nice -n 10 $R/$JT/julia -t1 --startup-file=no $proj $H/$P "$@" >> $L 2>&1
echo "exit $? ($(( $(date +%s) - t0 )) s)" >> $L
tail -3 $L
