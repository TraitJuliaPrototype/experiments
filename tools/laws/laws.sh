#!/bin/bash
# Asks the laws of types and memberships of a Julia build. See README.md.
#   laws.sh <julia tree> [<TraitWorld tree> | plain] [--all] [--seed n] [--time s] [--jobs n] [--worlds n] [--law L1] [--case n] [--keep n] [--out dir]
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
JT=$(realpath $1); LIB=$2; shift 2; S=${LAWS_SCRATCH:-/p/tmp/$USER/tw/laws}; J=$JT/julia
export JULIA_PKG_OFFLINE=true TMPDIR=$S/tmp JULIA_SESSION_STORE=0 JULIA_NUM_THREADS=1 JULIA_LOAD_PATH='@:@stdlib'; mkdir -p $TMPDIR $S/out
hj=$(git -C $JT rev-parse --short=10 HEAD); export JULIA_DEPOT_PATH=$S/depot-$hj:$R/.julia-depot:
echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $hj$(git -C $JT diff --quiet HEAD || echo +dirty), TraitWorld $([ $LIB = plain ] && echo none || git -C $LIB rev-parse --short HEAD 2>/dev/null || basename $LIB), tool $(git -C $H rev-parse --short HEAD)$(git -C $H diff --quiet HEAD -- . || echo +dirty)"
if [ $LIB = plain ]; then L="--plain"; else LIB=$(realpath $LIB); L="--lib $LIB"; case " $* " in *' --all '*) F=--compile-by-facts=all ;; *) F= ;; esac; $J $F --startup-file=no --project=$LIB -e 'using TraitWorld' || exit 2; fi
exec $R/julia-vanilla/julia --startup-file=no -O1 $H/run.jl --julia $J --control $R/julia-vanilla/julia $L --out $S/out/$$ "$@"
