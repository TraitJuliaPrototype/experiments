#!/bin/bash
# W-194 review (E-624, item 1): probe_rshapes.jl on the fix, vanilla and next, one after another. RLIMIT per run (s).
#     tools-local/onnode.sh -c 4 -m 16G -t 0:45:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
for t in "fix wt/w194-julia 90" "vanilla julia-vanilla 90" "next julia-next 60"; do
  set -- $t
  RLIMIT=$3 nice -n 10 $R/$2/julia --startup-file=no $H/probe_rshapes.jl $1 > $H/logs/rshapes-$1.log 2>&1
  cat $H/logs/rshapes-$1.log
done
