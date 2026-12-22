#!/bin/bash
# w352-review (E-716): fuzz357.jl on `next` and the fix, K seeds each. fuzz.sh <seconds> <K>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; L=$H/logs/fuzz.log; echo "# fuzz $(date -Is) $(hostname)" > $L.tmp
for c in next:julia-next fix:wt/w352-julia; do IFS=: read n t <<< $c; DEP=$R/wt/w352r-depot/$n
  for k in $(seq $2); do ( JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib timeout -k 5 $(( ${1%.*} * 2 + 60 )) $R/$t/julia --depwarn=no --startup-file=no $H/prog/fuzz357.jl $k $1 2>&1 | grep -E '^fuzz|^    (FNAME|before)|^ERROR|signal' | head -60 | cut -c1-900 | sed "s/^/$n: /" > $DEP/fuzz-$k.out ) & done; done; wait
for n in next fix; do for k in $(seq $2); do cat $R/wt/w352r-depot/$n/fuzz-$k.out; done; done >> $L.tmp; mv $L.tmp $L
