# noread (E-1016): the trees and the setting. A=base: the head before (`tjoin` merged: julia f8d7124bbc, TraitWorld eee5c84, TraitTables 1167d9a; read only). A=noread: the stage. A=merged: the stage with `result` and `btime` (branch `merge4`). A=plain: v1.13.2.
# Depots and scratch are in /p/tmp (not backed up).
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$H/..; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
S=/p/tmp/$USER/tw/noread; export A=${A:-noread} JULIA_PKG_OFFLINE=true TMPDIR=$S/tmp; mkdir -p $TMPDIR $H/logs
case $A in base) JT=$W/tjoin-julia ROOT=$W/noread-base-root ;; plain) JT=$R/julia-vanilla ROOT=$W/noread-base-root ;; noread) JT=$W/noread-julia ROOT=$W/noread-root ;; merged) JT=$W/result-julia ROOT=$W/result-root ;; esac; export JT ROOT TW_ROOT=$ROOT LIB=$ROOT/TraitWorld WORK=$ROOT/work
export JULIA_DEPOT_PATH=${DEPOT:-$S/depot-$A-$(git -C $JT rev-parse --short=7 HEAD)}:$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}
export JULIA_LOAD_PATH="@:@stdlib"
J="$JT/julia --startup-file=no"; export JULIA_SESSION_STORE=${STORE:-0}
upstream() { UP=$TMPDIR/work-up-$A; mkdir -p $UP; cp -n $W/price-tmp/work-up-lab/*.{toml,csv} $UP/; export UP JULIA_DEPOT_PATH=${JULIA_DEPOT_PATH%%:*}:$W/ux1-depot-plain:$R/.julia-depot:; }
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), $A: julia $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet HEAD || echo +dirty), TraitWorld $(git -C $LIB rev-parse --short HEAD), TraitDifferentialEquations $(git -C $ROOT/TraitDifferentialEquations rev-parse --short HEAD), sources $(git -C $H rev-parse --short HEAD)"; }
# comp's packages with this stage's library
comp_work() { WC=$S/comp-work-$A; if ! [ -d $WC/env-real ]; then mkdir -p $WC; cp -r $W/turn-comp-work-turn/. $WC/; find $WC -name "*.toml" | xargs sed -i "s#[^\"]*wt/turn-tw#$(realpath $LIB)#g; s#[^\"]*wt/turn-exp/#$(realpath $ROOT/experiments)/#g"; fi; export WC JULIA_LOAD_PATH="@:$WC/env-real:@stdlib"; }
