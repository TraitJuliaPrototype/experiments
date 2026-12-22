#!/bin/bash
# w352-review: the proposed gates on `next`, the fix, and the probe build with the proposed fixes on; and how many blocks of
# natural.jl run before the fix fails (6 processes, values checked as they come). Logs logs/newgates.log, logs/natural-n.log
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; L=$H/logs/newgates.log; echo "# newgates $(date -Is) $(hostname) library $(git -C $R/TraitWorld log -1 --format=%h)" > $L
for c in next:julia-next:0 fix:wt/w352-julia:0 r-allfixes:wt/w352r-julia:1; do IFS=: read n t e <<< $c; export JULIA_DEPOT_PATH=$R/wt/w352r-depot/gates-$n:$R/.julia-depot: W352R_ROOT=$e W352R_GEN=$e W352R_HOLD=$e W352R_BITS=$e
  for g in $H/gates/*.jl; do o=$(timeout -k 5 200 $R/$t/julia --startup-file=no --project=$R/TraitWorld $g 2>&1); rc=$?; echo "$n: $([ $rc = 0 ] && echo PASS || echo "FAIL ($rc)") $(echo "$o" | grep -aE 'n14[0-9]_[a-z_]*: |signal' | tail -1 | cut -c1-260)" >> $L; done; done
D=$R/wt/w352r-depot/fix; export JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_LOAD_PATH=$D/pkgs:@stdlib; M=$H/logs/natural-n.log; echo "# natural-n $(date -Is) $(hostname) the fix" > $M
for N in 50 100 200 400 800; do for k in 1 2 3 4 5 6; do ( o=$($R/wt/w352-julia/julia --startup-file=no $H/prog/natural.jl $N 2>&1); rc=$?; echo "N=$N $k: exit $rc $(echo "$o" | grep -aE '^natural|signal' | head -1 | cut -c1-260)" >> $M ) & done; wait; done; sort -V -o $M $M
