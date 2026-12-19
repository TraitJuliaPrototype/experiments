#!/bin/bash
# Review of f294: run a probe on a julia tree with the review's depot. Logs: logs/<probe>-<label>.log
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label> <julia tree> <probe.jl> [args...]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; JT=$2; P=$3; shift 3
export JULIA_DEPOT_PATH=$R/wt/f294-review-depot:${EXTRA_DEPOT:+$R/$EXTRA_DEPOT:}$R/.julia-depot:
L=$H/logs/$(basename $P .jl)-$label.log
echo "# $(basename $P) $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h)" > $L
nice -n 10 $R/$JT/julia -t1 --startup-file=no ${PROJ:+--project=$PROJ} $H/$P "$@" >> $L 2>&1
echo "exit $?" >> $L
tail -3 $L
