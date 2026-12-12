#!/bin/bash
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
JULIA_DEPOT_PATH=$W/wt/fts3-depot-heads:$W/.julia-depot: nice -n 10 $W/julia-next/julia --startup-file=no --project=$H/env-odecore-heads $H/diag_leak.jl > $H/logs/diag-leak-$1.txt 2>&1
