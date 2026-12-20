#!/bin/bash
# ne3: gate n36 (the library's own code in the deep class, or behind a run-time site) on the ne3 builds, with a depot of
# its own; then image.sh's probe of the library's image.
#     tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash wt/ne3-exp/implementation/ne3/n36.sh <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
JULIA_DEPOT_PATH=$R/wt/ne3-depot-n36:$R/.julia-depot: nice -n 10 $R/wt/ne3-julia/julia --startup-file=no --project=$R/wt/ne3-tw $R/experiments/implementation/gates/n36_library_deep.jl > $H/logs/n36-$1.txt 2>&1
echo "n36 exit $?" >> $H/logs/n36-$1.txt
bash $H/image.sh $1
