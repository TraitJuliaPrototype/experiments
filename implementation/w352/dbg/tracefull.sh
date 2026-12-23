#!/bin/bash
# w352: one way of prog/p352.jl with the runtime's trace, unfiltered: logs/tracefull-<label>-<way>.log
H=$(cd "$(dirname "$0")/.." && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; w=$4
export JULIA_DEPOT_PATH=$R/wt/w352-depot/session-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
JULIA_MEMBER_TRACE=1 JULIA_MEMBER_CHECKS_REPORT=2 timeout 300 nice -n 10 $T/julia --startup-file=no --project=$LIB $H/prog/p352.jl $w > $H/logs/tracefull-$label-$w.log 2>&1
echo "exit $?" >> $H/logs/tracefull-$label-$w.log
