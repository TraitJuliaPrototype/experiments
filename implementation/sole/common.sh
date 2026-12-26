# sole (E-1011): the trees and the setting. STAGE=sole (default): this stage's library and Julia; STAGE=turn: where it began (trees only read), with
# the engine on; ENGINE=off there: the check a user had. DSET=<name>: a depot of its own for a set of runs. STORE=1: the store across sessions on.
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$AH/..
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export STAGE=${STAGE:-sole} ENGINE=${ENGINE:-on} JULIA_PKG_OFFLINE=true SCRATCH=/p/tmp/$USER/tw/sole TMPDIR=/p/tmp/$USER/tw/sole JULIA_SESSION_STORE=${STORE:-0}; mkdir -p $TMPDIR $AH/logs
export TW_ROOT=$W/$STAGE-root; export JT=${JT2:-$W/$STAGE-julia} ROOT=$W/$STAGE-root LIB=${TW2:-$W/$STAGE-tw} ARM=$STAGE-$ENGINE
DEP0=$W/sole-depot/$ARM; [ -z "$DSET" ] || DEP0=$SCRATCH/depot-$DSET-$ARM
export JULIA_DEPOT_PATH=$DEP0:$R/.julia-depot: JULIA_LOAD_PATH="@:@stdlib"; mkdir -p ${JULIA_DEPOT_PATH%%:*}
[ $ENGINE = on ] && grep -q bounds_engine $LIB/src/TraitWorld.jl && export JULIA_LOAD_PATH="@:$I/ne8b/prefs-on:@stdlib"      # (the preference is gone with this stage)
J="$JT/julia --startup-file=no"
heads() { for r in TraitWorld TraitTables TraitCSV TraitMakie TraitDifferentialEquations; do echo -n "$r $(git -C $ROOT/$r rev-parse --short HEAD)$(git -C $ROOT/$r diff --quiet HEAD -- . || echo +dirty) "; done; echo; }
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet HEAD || echo +dirty), arm $ARM, sources $(git -C $AH rev-parse --short HEAD)"; heads; }
