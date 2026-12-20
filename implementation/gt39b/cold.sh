#!/bin/bash
# E-654 proxy: three fresh processes per core, each the bounds check's first (cold) and later (warm) calls. env-<core>-bounds from gt39.sh.
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true; unset JULIA_TW_ENGINE JULIA_TW_PACKAGE_CHECK
tag=$1
for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
  IFS=: read lab pkg mod <<< "$l"
  for i in 1 2 3; do
    JULIA_DEPOT_PATH=$R/wt/gt39b-depot-bounds:$R/.julia-depot: nice -n 10 $R/julia-next/julia --startup-file=no --project=$R/wt/gt39b-exp/implementation/fts3/env-$lab-bounds $H/cold.jl $pkg $mod > $H/logs/cold-$lab-$tag-$i.txt 2>&1
    echo "$lab run $i exit $?"
  done
done
