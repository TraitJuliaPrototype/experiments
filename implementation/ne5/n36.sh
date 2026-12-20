#!/bin/bash
# Gate n36 (the library's deep code) with the engine off (the library as users get it) and compiled in.
#     tools-local/onnode.sh -c 4 -t 0:50:00 -m 24G -- bash wt/ne5-exp/implementation/ne5/n36.sh <label>
source "$(dirname "$0")/common.sh"
for st in off on; do
  export SETTING=$st; source $H/common.sh   # (exported: `header` reads it; the review of ne5, F10)
  L=$H/logs/n36-$st-$1.txt; header > $L
  JULIA_DEPOT_PATH=$R/wt/ne5-depot-n36-$st:$R/.julia-depot: nice -n 10 $J --project=$LIB $H/../gates/n36_library_deep.jl >> $L 2>&1
  echo "n36 ($st) exit $?" >> $L; tail -4 $L
done
