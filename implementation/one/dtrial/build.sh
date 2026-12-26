#!/bin/bash
# the trial's Julia: a copy of wt/own-julia (6ae09a5637, no .git) in /p/tmp/$USER/tw/one/dtrial with trial.patch; only libjulia-internal is built again, the system image stays.   tools-local/onnode.sh -c 16 -m 30G -t 0:30:00 -- <this> [script …]
source /p/projects/coen/julia-trait-bound/env.sh > /dev/null 2>&1; ulimit -c 0; O=/p/tmp/$USER/tw/one; A=$(cd "$(dirname "$0")" && pwd)
cd $O/dtrial && make -C src -j16 release > $O/tmp/dbuild.log 2>&1 || { tail -20 $O/tmp/dbuild.log; exit 1; }
export JULIA_DEPOT_PATH=$O/depot-d:/p/projects/coen/julia-trait-bound/.julia-depot: JULIA_PKG_OFFLINE=true TMPDIR=$O/tmp JULIA_SESSION_STORE=0
for s in "$@"; do timeout 1500 $O/dtrial/julia --startup-file=no --project=$O/droot/work $A/$s.jl > $A/../logs/dtrial_$s.log 2>&1; echo "$s exit $?"; done
