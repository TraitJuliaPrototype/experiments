#!/bin/bash
# E-662 (GT-39; as E-655): a package's precompile, TableCore and ODECore, each precompile a process of its own
# (../fts3/gt39.jl), three runs per arm, interleaved. Two settings, each with a depot of its own (wt/ne4-depot-gt39-<s>):
#   off: the library as users get it (the engine not compiled in): plain and the present check (warn mode);
#   on:  the engine compiled in (prefs-on), JULIA_TW_ENGINE=bounds: plain and the bounds engine (warn mode).
#     tools-local/onnode.sh -c 4 -m 24G -t 1:30:00 -- bash wt/ne4-exp/implementation/ne4/gt39.sh <tag> [off] [on]
source "$(dirname "$0")/common.sh"
tag=$1; shift
for st in ${@:-off on}; do
  SETTING=$st source $H/common.sh
  if [ $st = on ]; then export JULIA_TW_ENGINE=bounds; else unset JULIA_TW_ENGINE; fi
  export GT39_SEQ="false true false true false true"
  for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
    IFS=: read lab pkg mod <<< "$l"
    E=$H/env-$lab; mkdir -p $E
    cp $H/../ft4/env-$lab/Project.toml $E/
    sed "s|/[^\"]*/wt/ft1-tw|$LIB|" $H/../ft4/env-$lab/Manifest.toml > $E/Manifest.toml
    JULIA_DEPOT_PATH=$R/wt/ne4-depot-gt39-$st:$R/.julia-depot: nice -n 10 $J --project=$E $H/../fts3/gt39.jl $pkg $mod $lab-$st \
      > $H/logs/gt39-$lab-$st-$tag.txt 2>&1
    echo "$lab $st exit $?: $(grep -c '^precompile' $H/logs/gt39-$lab-$st-$tag.txt) runs"
  done
done
