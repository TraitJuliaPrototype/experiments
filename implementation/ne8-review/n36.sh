#!/bin/bash
# ne8-review: gate n36 (the library's deep code), the engine off and compiled in, for one library.
#     LIB=wt/ne8-tw tools-local/onnode.sh -c 4 -t 0:50:00 -m 24G -- bash <this> <label>
export JT=${JT:+$(cd $JT && pwd)} LIB=$(cd ${LIB:-wt/ne8-tw} && pwd)
for st in off on; do
  export SETTING=$st; source "$(dirname "$0")/common.sh"
  L=$H/logs/n36-$(basename $LIB)-$st-$1.txt; header > $L
  JULIA_DEPOT_PATH=$DB/n36-$ARM:$R/.julia-depot: nice -n 10 $J --project=$LIB $H/../gates/n36_library_deep.jl >> $L 2>&1
  echo "n36 ($st) exit $?" >> $L; tail -3 $L | cut -c1-400
done
