#!/bin/bash
# b5: a program of this directory, its log in logs/.   tools-local/onnode.sh -c 4 -m 24G -t 40:00 -- bash wt/b5-exp/implementation/b5/run.sh <script.jl> <label> [args…]
B=$(cd "$(dirname "$0")" && pwd); W=$(cd "$B/../../.." && pwd); R=$(cd $W/.. && pwd); source $R/env.sh >/dev/null 2>&1; ulimit -c 0
T=$W/m510r-julia; LIB=$W/ne10-tw; D=$W/b5-depot; mkdir -p $D $B/logs
python3 $B/env.py ${ENVSRC:-$R/experiments/implementation/w156/env_demo} $LIB $D/env${ENVN:-} $R
export JULIA_PKG_OFFLINE=true JULIA_NUM_THREADS=1 JULIA_SESSION_STORE=0 JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_LOAD_PATH="@:$B/../ne8/prefs-on:@stdlib" B5R=$R
[ "${ENGINE:-on}" = off ] && export JULIA_LOAD_PATH="@:@stdlib"
f=$1 label=$2; shift 2; cd $B
{ echo "node $(hostname), $(date -Is), julia $(git -C $T log -1 --format=%h), TraitWorld $(git -C $LIB log -1 --format=%h), TraitTables $(git -C $R/TraitTables log -1 --format=%h), TraitDifferentialEquations $(git -C $R/TraitDifferentialEquations log -1 --format=%h)"
  timeout ${TL:-2000} $T/julia --startup-file=no --project=$D/env${ENVN:-} $f "$@"; echo "exit $?"; } 2>&1 | tee logs/$(basename $f .jl)-$label.log
