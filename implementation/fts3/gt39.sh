#!/bin/bash
# E-582 (W-192 FT-S2; GT-39; as E-578): the package check's precompile cost, TableCore and ODECore, in two settings:
#   heads: julia-next + TraitWorld (the current heads, a regression control); fts3: wt/fts3-julia + wt/fts3-tw.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -- bash experiments/implementation/fts3/gt39.sh <tag> [heads|fts3 …]
#   gt39b (E-654): setting heads = plain and present check on unified; setting bounds = TraitWorld ne2 with JULIA_TW_ENGINE=bounds (warn mode), the check arm only.
#     tools-local/onnode.sh … -- bash <this dir>/gt39.sh <tag> heads bounds
# Each setting has its own depot over the workspace's (wt/fts3-depot-<setting>) and its own environments (env-<label>-<setting>,
# FT-4's with the library's path replaced). Logs: logs/gt39-<label>-<setting>-<tag>.txt
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../../.." && pwd)   # R: the workspace (also from a worktree of the experiments, wt/<name>/implementation/fts3)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
tag=$1; shift
for st in ${@:-heads fts3}; do
  W=$R     # the workspace itself: the manifests name real paths
  case $st in heads) J=$W/julia-next/julia; LIB=$W/TraitWorld; unset JULIA_TW_ENGINE; export GT39_SEQ="false true false true false true" ;; fts3) J=$W/wt/fts3-julia/julia; LIB=$W/wt/fts3-tw ;;   bounds) J=$W/julia-next/julia; LIB=$W/wt/ne2-tw; export JULIA_TW_ENGINE=bounds; export GT39_SEQ="true true true" ;; esac
  for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
    IFS=: read lab pkg mod <<< "$l"
    E=$H/env-$lab-$st; mkdir -p $E
    cp $H/../ft4/env-$lab/Project.toml $E/
    sed "s|/[^\"]*/wt/ft1-tw|$LIB|" $H/../ft4/env-$lab/Manifest.toml > $E/Manifest.toml
    JULIA_DEPOT_PATH=$R/wt/gt39b-depot-$st:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=$E $H/gt39.jl $pkg $mod $lab-$st \
      > $H/../gt39b/logs/gt39-$lab-$st-$tag.txt 2>&1
    echo "$lab $st exit $?: $(grep -c precompile $H/../gt39b/logs/gt39-$lab-$st-$tag.txt) runs"
  done
done
