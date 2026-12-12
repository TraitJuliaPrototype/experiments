#!/bin/bash
# T-194: inspect one saved image (inspect.sh's images), its code at a stand-in by owner and worlds
#     tools-local/onnode.sh -c 4 -t 0:20:00 -- bash <this> <tag> <lab> <pkg> [heads|fts3]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
tag=$1; lab=$2; pkg=$3; st=${4:-fts3}
case $st in heads) J=$W/julia-next/julia ;; fts3) J=$W/wt/fts3-julia/julia ;; esac
D=$W/wt/fts3-images/$lab-$st-with; ji=$(ls $D/*.ji); so=$(ls $D/*.so)
JULIA_DEPOT_PATH=$W/wt/fts3-depot-img-$st:$W/.julia-depot: nice -n 10 $J --startup-file=no --project=$H/env-$lab-$st $H/inspect.jl $ji $so $pkg > $H/logs/inspect1-$lab-$st-$tag.txt 2>&1
grep -E "at a stand-in" $H/logs/inspect1-$lab-$st-$tag.txt | head -30
