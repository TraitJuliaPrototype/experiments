#!/bin/bash
# E-655's proxy, as E-654's (../gt39b/cold.sh) on the ne3 builds: three fresh processes per core, each the bounds check's
# first (cold) and later (warm) calls, with Julia's compile time. The environments and depot are gt39.sh's (setting ne3).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:30:00 -- bash wt/ne3-exp/implementation/ne3/cold.sh <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true; unset JULIA_TW_ENGINE JULIA_TW_PACKAGE_CHECK
tag=$1
for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
  IFS=: read lab pkg mod <<< "$l"
  for i in 1 2 3; do
    JULIA_DEPOT_PATH=$R/wt/ne3-depot-ne3:$R/.julia-depot: nice -n 10 $R/wt/ne3-julia/julia --startup-file=no --project=$H/env-$lab-ne3 $H/../gt39b/cold.jl $pkg $mod > $H/logs/cold-$lab-$tag-$i.txt 2>&1
    echo "$lab run $i exit $?"
  done
done
# what the check leaves on the package's own methods (left.jl), one process per core
for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
  IFS=: read lab pkg mod <<< "$l"
  JULIA_DEPOT_PATH=$R/wt/ne3-depot-ne3:$R/.julia-depot: nice -n 10 $R/wt/ne3-julia/julia --startup-file=no --project=$H/env-$lab-ne3 $H/left.jl $pkg $mod > $H/logs/left-$lab-$tag.txt 2>&1
  echo "$lab left exit $?"
done
