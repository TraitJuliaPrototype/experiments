#!/bin/bash
# FT-A3 step (c)'s preconditions (fc1): run a probe or gate on a julia tree with a depot of its own (DEPOT, default
# wt/fc1-depot; for julia-next wt/fc1-depot-next) and the workspace's TraitWorld (unified 929d206) unless PROJ names
# another project. Log: logs/<probe>-<label>.log. Extra environment (JULIA_RECORD_SESSION, JULIA_RECORD_SHADOW) passes.
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label> <julia tree> <probe.jl> [args...]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; JT=$2; P=$3; shift 3
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/fc1-depot}:$R/.julia-depot:
L=$H/logs/$(basename $P .jl)-$label.log
echo "# $(basename $P) $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty) TraitWorld $(git -C ${PROJ:-$R/TraitWorld} log -1 --format=%h 2>/dev/null) depot ${DEPOT:-wt/fc1-depot} session-records ${JULIA_RECORD_SESSION:-0}" > $L
t0=$(date +%s)
nice -n 10 $R/$JT/julia -t1 --startup-file=no --project=${PROJ:-$R/TraitWorld} $P "$@" >> $L 2>&1
echo "exit $? ($(( $(date +%s) - t0 )) s)" >> $L
tail -3 $L
