#!/bin/bash
# n36 and the corpus row U7 on the library's tree as it stands (the property keys' index)
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
export JULIA_DEPOT_PATH=$W/wt/ftt1-depot-amb:$W/.julia-depot:
J=$W/wt/ftt1-julia/julia
nice -n 10 $J --startup-file=no --project=$W/wt/ftt1-tw $R/experiments/implementation/gates/n36_library_deep.jl > $H/logs/diag_n36b-$1.log 2>&1; echo "n36 exit $?" >> $H/logs/diag_n36b-$1.log
nice -n 10 $J --startup-file=no --project=$W/wt/ftt1-tw $R/experiments/implementation/must-refuse/run.jl U7 U1 T6 >> $H/logs/diag_n36b-$1.log 2>&1
tail -6 $H/logs/diag_n36b-$1.log | cut -c1-200
