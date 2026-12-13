#!/bin/bash
# FT-T2 after the review (E-591): proftree.jl on the stage, below the rule-16 line of the boundary pass.
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source $R/env.sh > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
JULIA_DEPOT_PATH=$W/wt/ftt2-depot-mftt2:$W/.julia-depot: nice -n 10 $W/wt/ftt2-julia/julia --startup-file=no --project=$H/env-odecore-ftt2 $H/proftree.jl ODECore ODECore odecore-ftt2-t1 'package.jl:117' > $H/logs/proftree-odecore-ftt2-t1.log 2>&1
echo "exit $?" >> $H/logs/proftree-odecore-ftt2-t1.log
