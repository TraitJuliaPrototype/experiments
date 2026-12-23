#!/bin/bash
# race3.sh : race_steps.jl (three runs) on both arms.   tools-local/onnode.sh -c 4 -m 24G -t 0:30:00 -- bash <this>
set -eu; ulimit -c 0; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); L=$H/logs; W=$R/wt/ftbr-work
export JULIA_DEPOT_PATH=$R/wt/ftbr-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
for a in base:s475r-julia2 stage:ftb-julia2; do n=${a%:*} J=$R/wt/${a#*:}/julia
  for i in 1 2 3; do timeout 300 $J -t 2 --startup-file=no $H/race_steps.jl > $L/steps-$n-$i.log 2>&1 || echo "exit $?" >> $L/steps-$n-$i.log; done
done; echo done
