#!/bin/bash
# closure_types on a julia tree and a library tree, for a package's check (default: the ODE port's core, FT-T2's env).
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label> [julia tree] [env] [depot]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
T=${2:-wt/ftt2-julia}; E=${3:-$R/experiments/implementation/ftt2/env-odecore-ftt2}; DEP=${4:-$W/wt/ftt2-depot-mftt2}
JULIA_DEPOT_PATH=$DEP:$W/.julia-depot: nice -n 10 $W/$T/julia --startup-file=no --project=$E $H/closure_types.jl ODECore ODECore > $H/logs/closure-types-$1.txt 2>&1
echo "exit $?" >> $H/logs/closure-types-$1.txt
