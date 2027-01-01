#!/bin/bash
# The same worlds on two builds: where the second answers otherwise. See README.md.
#   compare.sh <julia tree A> <julia tree B> <TraitWorld tree> [<TraitWorld tree of B>] [--time s] [--seed n] [--jobs n] [--all]
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
A=$1; B=$(realpath $2); L=$3; shift 3; L2=$L; case "$1" in --*|"") ;; *) L2=$1; shift ;; esac; L2=$(realpath $L2)
S=${LAWS_SCRATCH:-/p/tmp/$USER/tw/laws}; hj=$(git -C $B rev-parse --short=10 HEAD); export LAWS_DEPOT2=$S/depot-$hj:$R/.julia-depot:
echo "the second build: julia $hj$(git -C $B diff --quiet HEAD || echo +dirty), TraitWorld $(git -C $L2 rev-parse --short HEAD 2>/dev/null || basename $L2)"
mkdir -p $S/tmp; case " $* " in *' --all '*) F=--compile-by-facts=all ;; *) F= ;; esac; TMPDIR=$S/tmp JULIA_PKG_OFFLINE=true JULIA_LOAD_PATH='@:@stdlib' JULIA_DEPOT_PATH=$LAWS_DEPOT2 $B/julia $F --startup-file=no --project=$L2 -e 'using TraitWorld' || exit 2
exec bash $H/laws.sh $A $L --against $B/julia --lib2 $L2 "$@"
