#!/bin/bash
# w352-review (E-719): sticky.jl fail tests on the probe build (counters) and the fix: Base's test files after one failure
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; L=$H/logs/sticky-fail.log; echo "# sticky-fail $(date -Is) $(hostname)" > $L
for c in next:julia-next fix:wt/w352-julia r:wt/w352r-julia; do IFS=: read n t <<< $c; DEP=$R/wt/w352r-depot/$n
 ( o=$(env JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib timeout -k 5 1200 $R/$t/julia -t1 --startup-file=no $H/prog/sticky.jl fail tests 2>&1); rc=$?; echo "$o" | grep -E '^sticky|signal|Internal' | cut -c1-260 | sed "s/^/$n: /" >> $L; echo "$n: exit $rc" >> $L ) & done; wait
