#!/bin/bash
# FT-A3 (a), E-598: the comparison set with the record's shadow log on, each case in a fresh process, one thread; each
# case's log in logs/shadow-<case>-<label>.log (the readers' lines) and logs/run-<case>-<label>.log (the run, the totals).
#     tools-local/onnode.sh -c 4 -m 48G -t 2:00:00 -- bash <this> <label> [cprows session rows tablecore odecore …]
# The gates of the comparison set: SHADOW=1 bash check.sh <label> 'n9_*' 'n74_*' 'n8[345]_*' 'n95_*' 'n101_*'
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
label=$1; shift
J=$R/${JT:-wt/fta3a-julia}/julia
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/fta3a-depot}:$R/.julia-depot:
for c in ${@:-cprows session rows tablecore odecore}; do
  env=$H/env; [ $c = odecore ] && env=$H/env-odecore
  export JULIA_RECORD_SHADOW=$H/logs/shadow-$c-$label.log; : > $JULIA_RECORD_SHADOW
  t0=$(date +%s)
  nice -n 10 $J -t1 --startup-file=no --project=$env $H/shadow.jl $c > $H/logs/run-$c-$label.log 2>&1
  echo "$c: exit $? ($(( $(date +%s) - t0 )) s) $(grep -c . $JULIA_RECORD_SHADOW) shadow lines"
done
