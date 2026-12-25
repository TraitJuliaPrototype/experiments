# join: the trees and the setting. STAGE=join (default): the merged trees of this stage; STAGE=next: `next` c6ebde54d0 (stage drops), the library 5df2936 and the ports as merged, read only.
# STAGE=oldode: join with the ODE port before stage ode (3618806); STAGE=nextlib: the julia of join with the library and ports of `next` (parts.sh).
# STAGE=warn: join with a mode line in ODECore (`@warn_not_fully_typed @trait_module check = bounds`), a copy of the port outside git (modes.sh).
# DSET=<name>: a depot of its own for a set of runs.
# ENGINE=on: the bounds check compiled in (the library's preference). STORE=1: the store across sessions on, as a user has it (env.sh turns it off).
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$AH/..
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export STAGE=${STAGE:-join} ENGINE=${ENGINE:-off} JULIA_PKG_OFFLINE=true TMPDIR=$W/join-tmp; mkdir -p $TMPDIR $AH/logs
case $STAGE in join) JT=$W/join-julia ROOT=$W/join-root ;; next) JT=$W/drops-julia ROOT=$W/drops-root ;; oldode) JT=$W/join-julia ROOT=$W/join-tmp/oldode-root ;; nextlib) JT=$W/join-julia ROOT=$W/join-tmp/nextlib-root ;; warn) JT=$W/join-julia ROOT=$W/join-tmp/warn-root ;; esac; export JT ROOT WORK=${XWORK:-$ROOT/work} ARM=$STAGE-$ENGINE
export JULIA_DEPOT_PATH=${DEPOT:-$W/join-depot/${DSET:+$DSET-}$ARM}:$R/.julia-depot: JULIA_LOAD_PATH="@:@stdlib"; mkdir -p ${DEPOT:-$W/join-depot/${DSET:+$DSET-}$ARM}
[ $ENGINE = on ] && export JULIA_LOAD_PATH="@:$I/ne8b/prefs-on:@stdlib"
J="$JT/julia --startup-file=no"
heads() { for r in TraitWorld TraitTables TraitCSV TraitMakie TraitDifferentialEquations; do echo -n "$r $(git -C $ROOT/$r rev-parse --short HEAD)$(git -C $ROOT/$r diff --quiet HEAD -- . || echo +dirty) "; done; echo; }
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet HEAD || echo +dirty), arm $ARM, sources $(git -C $AH rev-parse --short HEAD)"; heads; }
export JULIA_SESSION_STORE=${STORE:-0}
