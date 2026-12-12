#!/bin/bash
# FT-S3: gate n101 alone with its output kept.  tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
JULIA_DEPOT_PATH=$W/wt/fts3-depot:$W/.julia-depot: nice -n 10 $W/wt/fts3-julia/julia --startup-file=no --project=$W/wt/fts3-tw $R/experiments/implementation/gates/n101_trait_base_surface.jl > $H/logs/n101-$1.log 2>&1
