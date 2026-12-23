#!/bin/bash
# w352-review (E-715): known.jl on `next`, the fix, the fix with the ended block rooted, and that with the block's ending by
# failed notes; K processes each
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; L=$H/logs/known${SUFFIX:-}.log; echo "# known $(date -Is) $(hostname)" > $L
for w in ${WAYS:-fold}; do for g in ${GAPS:-5 50}; do for c in next:julia-next:X=1:Y=1 fix:wt/w352-julia:X=1:X=1 rooted:wt/w352r-julia:W352R_ROOT=1:X=1 rooted+gen:wt/w352r-julia:W352R_ROOT=1:W352R_GEN=1 rooted+gen+hold:wt/w352r-julia:W352R_ROOT=1:"W352R_GEN=1 W352R_HOLD=1"; do [ -n "${ONLY:-}" ] && [ "${c%%:*}" != "$ONLY" ] && continue; IFS=: read n t e f <<< $c; l=$n; case $n in rooted*) l=r;; esac
  DEP=$R/wt/w352r-depot/$l
  for k in $(seq ${K:-3}); do ( o=$(env JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib $e $f timeout -k 5 90 $R/$t/julia -t 2 --startup-file=no $H/prog/known.jl $w ${SECS:-40} $g 2>&1); rc=$?
    echo "$w gap $g $n $k: exit $rc: $(echo "$o" | grep -E '^known: (block|func|fold)|signal|rror:' | head -2 | tr '\n' ' ' | cut -c1-300)" >> $L ) & done; done; wait; done; done; sort -o $L $L
