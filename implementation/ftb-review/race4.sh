#!/bin/bash
# race4.sh : race_two.jl and race_accept.jl again on both arms.   tools-local/onnode.sh -c 4 -m 24G -t 0:30:00 -- bash <this>
set -eu; ulimit -c 0; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); L=$H/logs; W=$R/wt/ftbr-work
export JULIA_DEPOT_PATH=$R/wt/ftbr-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
for a in base:s475r-julia2 stage:ftb-julia2; do n=${a%:*} J=$R/wt/${a#*:}/julia
  timeout 300 $J -t 2 --startup-file=no --project=$W/tw-$n $H/race_two.jl 30 > $L/two-$n.log 2>&1 || echo "exit $?" >> $L/two-$n.log
  timeout 400 $J -t 3 --startup-file=no --project=$W/tw-$n $H/race_accept.jl 100 1 tiny > $L/accept-tiny2-$n.log 2>&1 || echo "exit $?" >> $L/accept-tiny2-$n.log
done; echo done
