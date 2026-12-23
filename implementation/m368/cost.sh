#!/bin/bash
# m368 (E-827): cost.jl on `next` and the fix, alternating processes on one node, one thread; user instructions by perf stat.
#     tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash <this> <rounds> <F>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; L=$H/logs/cost.log
echo "# cost $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | next $(git -C $R/wt/w352c-julia log -1 --format=%h) fix $(git -C $R/wt/m368-julia log -1 --format=%h)$(git -C $R/wt/m368-julia diff --quiet HEAD || echo +dirty)" > $L
for k in $(seq $1); do for w in plain traits; do for c in next:wt/w352c-julia fix:wt/m368-julia; do IFS=: read n t <<< $c
  DEP=$R/wt/m368-depot-$n; export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib
  perf stat -x, -e instructions:u -o $DEP/ps.txt $R/$t/julia -t1 --startup-file=no $H/prog/cost.jl $w $2 $([ $w = traits ] && echo 500 || echo 4000) 2>&1 | sed "s/^/$n: /" | cut -c1-330 >> $L
  echo "$n: $w $(grep instr $DEP/ps.txt | awk -F, '{printf "%.2f G instructions", $1/1e9}')" >> $L; done; done; done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
