# cycle: the trees and the setting. A=next: julia fb7cd8f45d (wt/price-lab, read only). A=cycle: the stage's julia. A=<other>: wt/<other>.
# The library and the ports are the same in all arms (wt/cycle-root) but where TWLIB names another. ENGINE=on: the bounds check compiled in.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$H/..; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export A=${A:-cycle} ENGINE=${ENGINE:-off} JULIA_PKG_OFFLINE=true TMPDIR=$W/cycle-tmp ROOT=$W/cycle-root; mkdir -p $TMPDIR $H/logs
case $A in next) JT=$W/price-lab ;; plain) JT=$R/julia-vanilla ;; cycle) JT=$W/cycle-julia ;; *) JT=$W/$A ;; esac; export JT TW_ROOT=$ROOT LIB=${TWLIB:-$ROOT/TraitWorld} WORK=$ROOT/work
export JULIA_DEPOT_PATH=${DEPOT:-$W/cycle-depot/${DSET:+$DSET-}$(git -C $JT rev-parse --short=7 HEAD)-$ENGINE}:$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}
export JULIA_LOAD_PATH="@:@stdlib"; [ $ENGINE = on ] && export JULIA_LOAD_PATH="@:$I/ne8b/prefs-on:@stdlib"
J="$JT/julia --startup-file=no"; export JULIA_SESSION_STORE=${STORE:-0}
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $A $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet HEAD || echo +dirty), TraitWorld $(git -C $LIB rev-parse --short HEAD), engine $ENGINE, sources $(git -C $H rev-parse --short HEAD)"; }
