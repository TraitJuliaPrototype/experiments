# edge: the trees and the setting. A=next: julia 569d9b62df (wt/join-julia, read only). A=edge: the stage's julia. Library and ports are the same in both arms (wt/edge-root). ENGINE=on: the bounds check
# compiled in. NEXTJT=<tree>: another base, the merged build's is wt/price-julia (0b4faef7e2). STORE=1: the store across sessions on (env.sh turns it off). DSET=<name>: a depot of its own for a set of runs.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$H/..; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export A=${STAGE:-${A:-edge}}; export ENGINE=${ENGINE:-off} JULIA_PKG_OFFLINE=true TMPDIR=$W/edge-tmp ROOT=$W/edge-root; mkdir -p $TMPDIR $H/logs
case $A in next) JT=${NEXTJT:-$W/join-julia} ;; edge) JT=$W/edge-julia ;; *) JT=$W/$A ;; esac; export JT TW_ROOT=$ROOT LIB=$ROOT/TraitWorld WORK=$ROOT/work
export JULIA_DEPOT_PATH=${DEPOT:-$W/edge-depot/${DSET:+$DSET-}$A-$ENGINE}:$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}
export JULIA_LOAD_PATH="@:@stdlib"; [ $ENGINE = on ] && export JULIA_LOAD_PATH="@:$I/ne8b/prefs-on:@stdlib"
J="$JT/julia --startup-file=no"; export JULIA_SESSION_STORE=${STORE:-0}
export STAGE=$A ARM=$A-$ENGINE AH=$H
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $A $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet HEAD || echo +dirty), TraitWorld $(git -C $LIB rev-parse --short HEAD), engine $ENGINE, sources $(git -C $H rev-parse --short HEAD)"; }
