#!/bin/bash
# race2.sh : race_accept.jl on the base and on the stage.   tools-local/onnode.sh -c 7 -m 32G -t 0:30:00 -- bash <this> <work|tiny> [seconds]
set -eu; ulimit -c 0; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); L=$H/logs; W=$R/wt/ftbr-work
export JULIA_DEPOT_PATH=$R/wt/ftbr-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
for a in base:s475r-julia2 stage:ftb-julia2; do n=${a%:*} J=$R/wt/${a#*:}/julia
  timeout 900 $J -t 3 --startup-file=no --project=$W/tw-$n $H/race_accept.jl ${2:-90} 1 $1 > $L/accept-$1-$n.log 2>&1 || echo "exit $?" >> $L/accept-$1-$n.log
done; echo done
