#!/bin/bash
# E-579 (W-192 FT-S2; GT-39; as E-578): the package check's precompile cost, TableCore and ODECore, in two settings:
#   heads: julia-next + TraitWorld (the current heads, a regression control); fts2: wt/fts2-julia + wt/fts2-tw.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -- bash experiments/implementation/fts2/gt39.sh <tag> [heads|fts2 …]
# Each setting has its own depot over the workspace's (wt/fts2-depot-<setting>) and its own environments (env-<label>-<setting>,
# FT-4's with the library's path replaced). Logs: logs/gt39-<label>-<setting>-<tag>.txt
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
tag=$1; shift
for st in ${@:-heads fts2}; do
  W=$(cd "$R/../.." && pwd)     # the workspace itself: the manifests name real paths
  case $st in heads) J=$W/julia-next/julia; LIB=$W/TraitWorld ;; fts2) J=$W/wt/fts2-julia/julia; LIB=$W/wt/fts2-tw ;; esac
  for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
    IFS=: read lab pkg mod <<< "$l"
    E=$H/env-$lab-$st; mkdir -p $E
    cp $R/experiments/implementation/ft4/env-$lab/Project.toml $E/
    sed "s|/[^\"]*/wt/ft1-tw|$LIB|" $R/experiments/implementation/ft4/env-$lab/Manifest.toml > $E/Manifest.toml
    JULIA_DEPOT_PATH=$R/wt/fts2-depot-$st:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=$E $H/gt39.jl $pkg $mod $lab-$st \
      > $H/logs/gt39-$lab-$st-$tag.txt 2>&1
    echo "$lab $st exit $?: $(grep -c precompile $H/logs/gt39-$lab-$st-$tag.txt) runs"
  done
done
