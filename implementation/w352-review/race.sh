#!/bin/bash
# w352-review (E-714): threads.jl shared, K processes, on the probe build: the ended block rooted, the stage's rule
# (`rule`) against ending a block where a noted use failed since its inference began (`gen`)
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; L=$H/logs/race.log; echo "# race $(date -Is) $(hostname)" > $L; DEP=$R/wt/w352r-depot/r
for c in rule:0 gen:1; do IFS=: read n g <<< $c; for k in $(seq ${K:-4}); do for T in 3 6; do
  ( o=$(env JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib W352R_ROOT=1 W352R_GEN=$g timeout -k 5 120 $R/wt/w352r-julia/julia -t $((T+1)) --startup-file=no $H/prog/threads.jl ${WAY:-shared} $T ${SECS:-60} 2>&1); rc=$?
    echo "$n T=$T $k: exit $rc: $(echo "$o" | grep -E '^threads|signal|rror' | head -3 | tr '\n' ' ' | cut -c1-600)" >> $L ) & done; [ $((k%2)) = 0 ] && wait; done; wait; done; sort -o $L $L
