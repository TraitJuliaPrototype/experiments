#!/bin/bash
# FT-A3 (b): the merge candidate's runs on the stage's trees, launched from the login node (each on a compute node):
# the corpus, the library's files, every gate and the stage's gates (c<label>); the four trimmed programs; the reports
# (E-601); then the suites (the ODE port, the forks' session check, NetworkDynamics' subset).
#     bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
cd $R; L=$1; F=$H
(tools-local/onnode.sh -c 8 -m 48G -t 3:00:00 -- bash $F/check.sh c$L corpus lib all 'wt:n10[89]_*' 'wt:n110_*' > $F/logs/c$L.out 2>&1; echo "exit $?" >> $F/logs/c$L.out) &
(tools-local/onnode.sh -c 8 -m 48G -t 2:00:00 -- bash $F/m-builds.sh $L > $F/logs/mb$L.out 2>&1; echo "exit $?" >> $F/logs/mb$L.out) &
(tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash -c "export JULIA_DEPOT_PATH=$R/wt/fta3b-depot-dev:$R/.julia-depot: JULIA_PKG_OFFLINE=true; nice -n 10 $R/wt/fta3b-julia/julia --startup-file=no --project=$R/wt/fta3b-tw $F/reports.jl" > $F/logs/reports-$L.log 2>&1; echo "exit $?" >> $F/logs/reports-$L.log) &
wait
(tools-local/onnode.sh -c 16 -m 64G -t 4:00:00 -- bash $F/suites.sh $L tde forks nd > $F/logs/suites$L.out 2>&1; echo "exit $?" >> $F/logs/suites$L.out)
