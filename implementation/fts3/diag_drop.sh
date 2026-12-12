#!/bin/bash
# T-194: ODECore precompiled with the check, the drop traced (TW_DROP_TRACE=1): is the code at a stand-in its image keeps
# made after the module end's drop?
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
J=$W/wt/fts3-julia/julia
code='p = Base.compilecache(Base.identify_package("ODECore")); println("FILES ", p)'
TW_DROP_TRACE=1 JULIA_TW_PACKAGE_CHECK=ODECore JULIA_DEPOT_PATH=$W/wt/fts3-depot-img-fts3:$W/.julia-depot: nice -n 10 $J --startup-file=no --project=$H/env-odecore-fts3 -e "$code" > $H/logs/diag-drop-$1.txt 2>&1
grep -E "^\[drop\]|FILES|ERROR" $H/logs/diag-drop-$1.txt | cut -c1-1500
