#!/bin/bash
# Gate n36 (the library's own code in the deep class, or behind a run-time site) in both settings: off (the library as
# users get it) and on (the bounds engine compiled in), each with a depot of its own.
#     tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash wt/ne4-exp/implementation/ne4/n36.sh <tag>
source "$(dirname "$0")/common.sh"
for st in off on; do
  SETTING=$st source $H/common.sh
  L=$H/logs/n36-$st-$1.txt; header > $L
  JULIA_DEPOT_PATH=$R/wt/ne4-depot-n36-$st:$R/.julia-depot: nice -n 10 $J --project=$LIB $R/wt/ne4-exp/implementation/gates/n36_library_deep.jl >> $L 2>&1
  echo "n36 ($st) exit $?" >> $L; tail -4 $L
done
