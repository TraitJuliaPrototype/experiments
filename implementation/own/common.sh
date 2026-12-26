# own: the trees and the setting. A=base: julia b0e918e1c4 (wt/memr-juliab, read only) with the libraries as merged (wt/own-base-root). A=own: the stage's julia, library and ports. A=plain: v1.13.2.
# ENGINE=on: the bounds check compiled in. Depots and scratch are in /p/tmp (not backed up).
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$H/..; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
S=/p/tmp/$USER/tw/own; export A=${A:-own} ENGINE=${ENGINE:-off} JULIA_PKG_OFFLINE=true TMPDIR=$S/tmp; mkdir -p $TMPDIR $H/logs
case $A in base) JT=$W/memr-juliab ROOT=$W/own-base-root ;; plain) JT=$R/julia-vanilla ROOT=$W/own-base-root ;; own) JT=$W/own-julia ROOT=$W/own-root ;; esac; export JT ROOT TW_ROOT=$ROOT LIB=$ROOT/TraitWorld WORK=$ROOT/work
export JULIA_DEPOT_PATH=${DEPOT:-$S/depot-$A-$(git -C $JT rev-parse --short=7 HEAD)-$ENGINE}:$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}
export JULIA_LOAD_PATH="@:@stdlib"; [ $ENGINE = on ] && export JULIA_LOAD_PATH="@:$I/ne8b/prefs-on:@stdlib"
J="$JT/julia --startup-file=no"; export JULIA_SESSION_STORE=${STORE:-0}
upstream() { UP=$TMPDIR/work-up-$A; mkdir -p $UP; cp -n $W/price-tmp/work-up-lab/*.{toml,csv} $UP/; export UP JULIA_DEPOT_PATH=${JULIA_DEPOT_PATH%%:*}:$W/ux1-depot-plain:$R/.julia-depot:; }
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), $A: julia $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet HEAD || echo +dirty), TraitWorld $(git -C $LIB rev-parse --short HEAD), TraitDifferentialEquations $(git -C $ROOT/TraitDifferentialEquations rev-parse --short HEAD), engine $ENGINE, sources $(git -C $H rev-parse --short HEAD)"; }
