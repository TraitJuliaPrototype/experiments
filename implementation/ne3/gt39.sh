#!/bin/bash
# E-655 (ne3; GT-39; as E-654): the package check's precompile cost, TableCore and ODECore, with the bounds engine's code in
# the library's image. Each precompile is a process of its own (../fts3/gt39.jl); three runs per arm, interleaved.
#   heads: julia-next + TraitWorld (unified): plain and the present check (warn mode), as E-654;
#   ne3:   wt/ne3-julia + wt/ne3-tw, JULIA_TW_ENGINE=bounds: plain and the bounds engine (warn mode).
#     tools-local/onnode.sh -c 4 -m 24G -t 1:30:00 -- bash wt/ne3-exp/implementation/ne3/gt39.sh <tag> [heads] [ne3]
# Each setting has its own depot over the workspace's (wt/ne3-depot-<setting>) and its own environments (env-<label>-<setting>,
# FT-4's with the library's path replaced). Logs: logs/gt39-<label>-<setting>-<tag>.txt
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
tag=$1; shift
for st in ${@:-heads ne3}; do
  case $st in
    heads) J=$R/julia-next/julia; LIB=$R/TraitWorld; unset JULIA_TW_ENGINE ;;
    ne3)   J=$R/wt/ne3-julia/julia; LIB=$R/wt/ne3-tw; export JULIA_TW_ENGINE=bounds ;;
  esac
  export GT39_SEQ="false true false true false true"
  for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
    IFS=: read lab pkg mod <<< "$l"
    E=$H/env-$lab-$st; mkdir -p $E
    cp $H/../ft4/env-$lab/Project.toml $E/
    sed "s|/[^\"]*/wt/ft1-tw|$LIB|" $H/../ft4/env-$lab/Manifest.toml > $E/Manifest.toml
    JULIA_DEPOT_PATH=$R/wt/ne3-depot-$st:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=$E $H/../fts3/gt39.jl $pkg $mod $lab-$st \
      > $H/logs/gt39-$lab-$st-$tag.txt 2>&1
    echo "$lab $st exit $?: $(grep -c '^precompile' $H/logs/gt39-$lab-$st-$tag.txt) runs"
  done
done
