#!/bin/bash
# fc1-review: run a probe on a julia tree with the review's own depot (wt/fc1-review-depot) in front of the workspace's.
# Log: logs/<probe>-<label>.log. Extra environment (JULIA_RECORD_SESSION, JULIA_RECORD_SHADOW) passes; PROJ names the
# project (default the workspace's TraitWorld, unified 929d206; PROJ=none for no project).
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label> <julia tree> <probe.jl> [args...]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; JT=$2; P=$3; shift 3
EXTRA=""; [ "$JT" = wt/fc1-julia ] && EXTRA="$R/wt/fc1-depot:"   # (the stage's depot read only, as a cache: Julia writes to the first)
export JULIA_DEPOT_PATH=$R/wt/fc1-review-depot:$EXTRA$R/.julia-depot:
L=$H/logs/$(basename $P .jl)-$label.log
proj="--project=${PROJ:-$R/TraitWorld}"; [ "${PROJ:-}" = none ] && proj=""
echo "# $(basename $P) $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) records ${JULIA_RECORD_SESSION:-0} args $*" > $L
t0=$(date +%s)
nice -n 10 $R/$JT/julia -t1 --startup-file=no $proj $P "$@" >> $L 2>&1
echo "exit $? ($(( $(date +%s) - t0 )) s)" >> $L
tail -2 $L
