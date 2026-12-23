#!/bin/bash
# race5.sh : interrupt.jl, four runs on each arm side by side.   tools-local/onnode.sh -c 8 -m 40G -t 0:10:00 -- bash <this>
set -u; ulimit -c 0; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); L=$H/logs; W=$R/wt/ftbr-work
export JULIA_DEPOT_PATH=$R/wt/ftbr-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
for a in base:s475r-julia2 stage:ftb-julia2; do n=${a%:*} J=$R/wt/${a#*:}/julia
  for i in 1 2 3 4; do { timeout 200 $J -t 1 --startup-file=no --project=$W/tw-$n $H/interrupt.jl 60 > $L/interrupt-$n-$i.log 2>&1 || echo "exit $?" >> $L/interrupt-$n-$i.log; } & done
done; wait
