#!/bin/bash
# ne3: compiled.jl for each core on the ne3 builds (the depot and environments of gt39.sh's setting ne3).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:30:00 -- bash wt/ne3-exp/implementation/ne3/compiled.sh <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true; unset JULIA_TW_ENGINE JULIA_TW_PACKAGE_CHECK
tag=$1
for l in ${CORES_:-tables:TraitTables:TableCore odecore:ODECore:ODECore}; do
  IFS=: read lab pkg mod <<< "$l"
  JULIA_DEPOT_PATH=$R/wt/ne3-depot-ne3:$R/.julia-depot: nice -n 10 $R/wt/ne3-julia/julia --startup-file=no --project=$H/env-$lab-ne3 $H/compiled.jl $pkg $mod $H/logs/trace-$lab-$tag.txt > $H/logs/compiled-$lab-$tag.txt 2>&1
  echo "$lab exit $?"
done
