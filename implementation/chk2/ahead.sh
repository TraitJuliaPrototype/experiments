#!/bin/bash
# chk2: ../b5s1/run.sh with this stage's Julia, library and depot.   [LIB=…] tools-local/onnode.sh -c 4 -m 32G -t 40:00 -- bash <this> <label>
B=$(cd "$(dirname "$0")" && pwd); W=$(cd "$B/../../.." && pwd); R=$(cd $W/.. && pwd); source $R/env.sh >/dev/null 2>&1; ulimit -c 0
T=$W/ops-julia2; LIB=$(cd ${LIB:-$W/chk2-tw} && pwd); A=$(basename $LIB); D=$W/chk2-depot/ahead-$A; mkdir -p $D $B/logs
python3 $B/../b5s1/env.py $R/experiments/implementation/w156/env_demo $LIB $D/env $R
export JULIA_PKG_OFFLINE=true JULIA_NUM_THREADS=1 JULIA_SESSION_STORE=0 JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_LOAD_PATH="@:$B/../ne8/prefs-on:@stdlib" B5R=$R
f=cores_ahead.jl label=$1-$A; cd $B/../b5s1
{ echo "node $(hostname), $(date -Is), julia $(git -C $T log -1 --format=%h), TraitWorld $(git -C $LIB log -1 --format=%h), TraitTables $(git -C $R/TraitTables log -1 --format=%h), TraitDifferentialEquations $(git -C $R/TraitDifferentialEquations log -1 --format=%h)"
  timeout ${TL:-2000} $T/julia --startup-file=no --project=$D/env $f; echo "exit $?"; date -Is; } 2>&1 | tee $B/logs/$(basename $f .jl)-$label.log
