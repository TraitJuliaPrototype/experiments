#!/bin/bash
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
JULIA_DEPOT_PATH=$W/wt/fts3-depot:$W/.julia-depot: $W/wt/fts3-julia/julia --startup-file=no --project=$W/wt/fts3-tw $H/diag_stop.jl > $H/logs/diag-stop-$1.txt 2>&1
