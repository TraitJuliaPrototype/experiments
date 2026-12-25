# whole: the trees and the setting. STAGE=base: the ports and the library of the merged heads; STAGE=px: the stage with probes/mode-ends.patch; ENGINE=on: the bounds check compiled in. STAGE=next: the merged heads with stage keep (read only).
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$AH/..
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export STAGE=${STAGE:-stage} ENGINE=${ENGINE:-off} JULIA_PKG_OFFLINE=true TMPDIR=$W/whole-tmp; mkdir -p $TMPDIR $AH/logs
# (the stage's julia: finding 908's bit; base and px have the merged one)
case $STAGE in stage) JT=$W/whole-julia ;; next) JT=$W/keep-julia ;; *) JT=$W/decl-julia ;; esac; export JT
case $STAGE in base) ROOT=$W/whole-base-root ;; next) ROOT=$W/keep-root ;; px) ROOT=$W/whole-px-root ;; *) ROOT=$W/whole-root ;; esac; export ROOT WORK=$ROOT/work ARM=$STAGE-$ENGINE
export JULIA_DEPOT_PATH=${DEPOT:-$W/whole-depot/$ARM}:$R/.julia-depot: JULIA_LOAD_PATH="@:@stdlib"; mkdir -p ${DEPOT:-$W/whole-depot/$ARM}
[ $ENGINE = on ] && export JULIA_LOAD_PATH="@:$I/ne8b/prefs-on:@stdlib"
J="$JT/julia --startup-file=no"
heads() { for r in TraitWorld TraitTables TraitCSV TraitMakie TraitDifferentialEquations; do echo -n "$r $(git -C $ROOT/$r rev-parse --short HEAD)$(git -C $ROOT/$r diff --quiet HEAD -- . || echo +dirty) "; done; echo; }
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short HEAD), arm $ARM, sources $(git -C $AH rev-parse --short HEAD)$(git -C $AH diff --quiet HEAD -- . ':!logs' || echo +dirty)"; heads; }
# (env.sh turns the store across sessions off; STORE=1 has it on, as a user does: what a session's checks leave is kept there)
export JULIA_SESSION_STORE=${STORE:-0}
