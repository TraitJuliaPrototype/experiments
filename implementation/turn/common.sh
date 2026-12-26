# turn: the trees and the setting. STAGE=turn (default): this stage's library and Julia; STAGE=switch: TraitWorld bbb971a on julia c45688476e, where the stage
# began (trees that are only read); STAGE=base: TraitWorld 4e093c2 on julia 0b4faef7e2, the base of stage `switch`, whose times the brief names.
# STAGE=sites: TraitWorld 60ffa2a (`switch`) on julia 52cd2771f3 (`sites`), trees only read.
# STAGE=rule: TraitWorld 60ffa2a on this stage's Julia (its part 1 alone).
# DSET=<name>: a depot of its own for a set of runs. ENGINE=on (default here)|off. STORE=1: the store across sessions on.
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$AH/..
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export STAGE=${STAGE:-turn} ENGINE=${ENGINE:-on} JULIA_PKG_OFFLINE=true TMPDIR=$W/turn-tmp; mkdir -p $TMPDIR $AH/logs
case $STAGE in rule) JT=$W/turn-julia ROOT=$W/switch-root ;; sites) JT=$W/sites-julia ROOT=$W/switch-root ;; turn) JT=$W/turn-julia ROOT=$W/turn-root ;; switch) JT=$W/cycle-julia ROOT=$W/switch-root ;; base) JT=$W/price-julia ROOT=$W/switch-base-root ;; esac
export JT ROOT WORK=${XWORK:-$ROOT/work} ARM=$STAGE-$ENGINE LIB=${TW2:-$(readlink -f $ROOT/TraitWorld)}
export JULIA_DEPOT_PATH=${DEPOT:-$W/turn-depot/${DSET:+$DSET-}$ARM}:$R/.julia-depot: JULIA_LOAD_PATH="@:@stdlib"; mkdir -p ${DEPOT:-$W/turn-depot/${DSET:+$DSET-}$ARM}
[ $ENGINE = on ] && export JULIA_LOAD_PATH="@:$I/ne8b/prefs-on:@stdlib"
J="$JT/julia --startup-file=no"
heads() { for r in TraitWorld TraitTables TraitCSV TraitMakie TraitDifferentialEquations; do echo -n "$r $(git -C $ROOT/$r rev-parse --short HEAD)$(git -C $ROOT/$r diff --quiet HEAD -- . || echo +dirty) "; done; echo; }
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet HEAD || echo +dirty), arm $ARM, sources $(git -C $AH rev-parse --short HEAD)"; heads; }
export JULIA_SESSION_STORE=${STORE:-0}
