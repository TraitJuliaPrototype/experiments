#!/bin/bash
# T-194: inspect an image file pair by path (inspect.jl)
#     tools-local/onnode.sh -c 4 -t 0:20:00 -- bash <this> <tag> <lab> <pkg> <ji> <so>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
tag=$1; lab=$2; pkg=$3; ji=$4; so=$5
JULIA_DEPOT_PATH=$W/wt/fts3-depot-img-fts3:$W/.julia-depot: nice -n 10 $W/wt/fts3-julia/julia --startup-file=no --project=$H/env-$lab-fts3 $H/inspect.jl $ji $so $pkg > $H/logs/inspect2-$lab-$tag.txt 2>&1
grep -E "the own methods|at a stand-in|restore failed|note:" $H/logs/inspect2-$lab-$tag.txt | head -12
