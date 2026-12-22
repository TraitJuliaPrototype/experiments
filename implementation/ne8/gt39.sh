#!/bin/bash
# GT-39 (as ../ne5/gt39.sh): TableCore's and ODECore's precompile, three runs per arm, without and with the package check
# (warn mode, JULIA_TW_PACKAGE_CHECK), each run a process of its own; off: the library as users get it (the present check);
# on: the engine compiled in by the preference, the engine of every module's end. (ne5's script set SETTING only for its
# `source`, and its header then read "on" for the off arm, the review of ne5, F10: here SETTING is exported.)
#     tools-local/onnode.sh -c 4 -t 1:55:00 -m 24G -- bash wt/ne8-exp/implementation/ne8/gt39.sh <label> [off] [on]
source "$(dirname "$0")/common.sh"
tag=$1; shift
for st in ${@:-off on}; do
  export SETTING=$st; source $H/common.sh
  export GT39_SEQ="false true false true false true"
  for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
    IFS=: read lab pkg mod <<< "$l"
    E=$H/env-$lab; mkdir -p $E
    cp $H/../ft4/env-$lab/Project.toml $E/
    sed "s|/[^\"]*/wt/ft1-tw|$LIB|" $H/../ft4/env-$lab/Manifest.toml > $E/Manifest.toml
    { header; JULIA_DEPOT_PATH=$R/wt/ne8-depot-gt39-$st:$R/.julia-depot: nice -n 10 $J --project=$E $H/../fts3/gt39.jl $pkg $mod $lab-$st; } \
      > $H/logs/gt39-$lab-$st-$tag.txt 2>&1
    echo "$lab $st exit $?: $(grep -c '^precompile' $H/logs/gt39-$lab-$st-$tag.txt) runs"
  done
done
