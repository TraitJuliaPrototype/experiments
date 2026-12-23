#!/bin/bash
# w352-review (E-713): natural.jl on the fix, on the fix with the ended block's code rooted, and on `next`; K processes each
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; L=$H/logs/natural.log; echo "# natural $(date -Is) $(hostname)" > $L
for c in next:julia-next:X=1 fix:wt/w352-julia:X=1 rooted:wt/w352r-julia:W352R_ROOT=1; do IFS=: read n t e <<< $c; l=$n; [ $n = rooted ] && l=r
  DEP=$R/wt/w352r-depot/$l
  for k in $(seq ${K:-4}); do ( o=$(env JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib $e timeout -k 5 150 $R/$t/julia --startup-file=no $H/prog/natural.jl 2000 60 2>&1); rc=$?
    echo "$n $k: exit $rc: $(echo "$o" | grep -E '^natural|signal|rror' | head -2 | tr '\n' ' ' | cut -c1-420)" >> $L ) & done; done; wait; sort -o $L $L
