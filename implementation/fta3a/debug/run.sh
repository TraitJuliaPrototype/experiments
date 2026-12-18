#!/bin/bash
# FT-A3 (a): a debugging script on the shadow tree: bash run.sh <script.jl> <env> <log>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/fta3a-depot-shadow-ode}:$R/.julia-depot:
export JULIA_RECORD_SHADOW=$H/shadow-debug.log; : > $JULIA_RECORD_SHADOW
nice -n 10 $R/${JT:-wt/fta3a-julia-s}/julia -t1 --startup-file=no --project=$2 $1 > $3 2>&1; echo "exit $?" >> $3
