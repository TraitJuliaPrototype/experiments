#!/bin/bash
# FT-L item 3 (E-587): the ports' loads with the per-replay log, on a julia tree (an image already written, the depot of
# loads.sh's or cmp.sh's run). The ODE port (w134/env_demo) and NetworkDynamics (ndport/env_unified).
#     tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> <label> <julia tree> <depot label>
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound; I=$H/..
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
J=$W/$2/julia; export JULIA_DEPOT_PATH=$W/wt/ftl-depot-$3:$W/.julia-depot:
JULIA_MEMBERSHIP_REPLAY_LOG=1 nice -n 10 $J -t 1 --startup-file=no --project=$I/w134/env_demo -e 'using TraitDifferentialEquations' 2> $H/logs/portprof-$1-ode.log
JULIA_MEMBERSHIP_REPLAY_LOG=1 nice -n 10 $J -t 1 --startup-file=no --project=$W/ndport/env_unified -e 'using NetworkDynamics' 2> $H/logs/portprof-$1-nd.log
gzip -f $H/logs/portprof-$1-ode.log $H/logs/portprof-$1-nd.log
echo done
