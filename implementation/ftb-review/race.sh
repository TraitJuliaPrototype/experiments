#!/bin/bash
# race.sh : question (a) on the base and on the stage, side by side.   tools-local/onnode.sh -c 16 -m 48G -t 0:40:00 -- bash <this>
set -eu; ulimit -c 0; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); L=$H/logs; W=$R/wt/ftbr-work
export JULIA_DEPOT_PATH=$R/wt/ftbr-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
for a in base:s475r-julia2 stage:ftb-julia2; do n=${a%:*} J=$R/wt/${a#*:}/julia
  $J -t1 --startup-file=no --project=$W/tw-$n -e 'Base.Precompilation.precompilepkgs(["TraitWorld"])' > $L/pre-$n.log 2>&1
  for i in 1 2 3; do timeout 300 $J -t 2 --startup-file=no $H/race_steps.jl > $L/steps-$n-$i.log 2>&1 || echo "exit $?" >> $L/steps-$n-$i.log; done
  timeout 600 $J -t 3 --startup-file=no --project=$W/tw-$n $H/race_session.jl 60 1 > $L/session-$n-1.log 2>&1 || echo "exit $?" >> $L/session-$n-1.log
  timeout 600 $J -t 3 --startup-file=no --project=$W/tw-$n $H/race_session.jl 20 0 > $L/session-$n-0.log 2>&1 || echo "exit $?" >> $L/session-$n-0.log
done; echo done
