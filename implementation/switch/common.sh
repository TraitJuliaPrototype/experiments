# switch: the trees and the setting. STAGE=switch (default): this stage's library; STAGE=base: TraitWorld 4e093c2, the same julia and ports.
# DSET=<name>: a depot of its own for a set of runs. ENGINE=on (default here): the bounds check compiled in (the library's preference). STORE=1: the store across sessions on.
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$AH/..
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export STAGE=${STAGE:-switch} ENGINE=${ENGINE:-on} JULIA_PKG_OFFLINE=true TMPDIR=$W/switch-tmp; mkdir -p $TMPDIR $AH/logs
JT=${JT:-$W/price-julia}; case $STAGE in switch) ROOT=$W/switch-root ;; base) ROOT=$W/switch-base-root ;; esac; export JT ROOT WORK=${XWORK:-$ROOT/work} ARM=$STAGE-$ENGINE LIB=$(readlink -f $ROOT/TraitWorld)
export JULIA_DEPOT_PATH=${DEPOT:-$W/switch-depot/${DSET:+$DSET-}$ARM}:$R/.julia-depot: JULIA_LOAD_PATH="@:@stdlib"; mkdir -p ${DEPOT:-$W/switch-depot/${DSET:+$DSET-}$ARM}
[ $ENGINE = on ] && export JULIA_LOAD_PATH="@:$I/ne8b/prefs-on:@stdlib"
J="$JT/julia --startup-file=no"
heads() { for r in TraitWorld TraitTables TraitCSV TraitMakie TraitDifferentialEquations; do echo -n "$r $(git -C $ROOT/$r rev-parse --short HEAD)$(git -C $ROOT/$r diff --quiet HEAD -- . || echo +dirty) "; done; echo; }
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet HEAD || echo +dirty), arm $ARM, sources $(git -C $AH rev-parse --short HEAD)"; heads; }
export JULIA_SESSION_STORE=${STORE:-0}
