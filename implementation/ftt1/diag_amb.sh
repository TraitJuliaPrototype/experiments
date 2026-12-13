#!/bin/bash
# the library's ambiguities at Dynamic's constructors (basetraits.jl's pairs), then basetraits.jl itself
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
export JULIA_DEPOT_PATH=$W/wt/ftt1-depot-amb:$W/.julia-depot:
J=$W/wt/ftt1-julia/julia
nice -n 10 $J --startup-file=no --project=$W/wt/ftt1-tw $H/diag_amb.jl > $H/logs/diag_amb-$1.log 2>&1
nice -n 10 $J --startup-file=no --project=$W/wt/ftt1-tw -e 'using Test, TraitWorld; include(joinpath(pkgdir(TraitWorld), "test", "basetraits.jl"))' >> $H/logs/diag_amb-$1.log 2>&1
echo "exit $?" >> $H/logs/diag_amb-$1.log; tail -15 $H/logs/diag_amb-$1.log
