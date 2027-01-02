# columns (E-1036): the trees and the setting. Julia c871c0bf98 (`wt/result-julia`, read only), TraitWorld e790344 (`wt/noread-tw`, branch `columns`), the ports of `wt/noread-root`.
# Depot and scratch are in /p/tmp (not backed up).
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$H/..; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
S=/p/tmp/$USER/tw/columns; export JULIA_PKG_OFFLINE=true TMPDIR=$S/tmp; mkdir -p $TMPDIR $H/logs
JT=$W/result-julia ROOT=$W/noread-root; export JT ROOT TW_ROOT=$ROOT LIB=$ROOT/TraitWorld WORK=$ROOT/work
export JULIA_DEPOT_PATH=$S/depot:$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}
export JULIA_LOAD_PATH="@:@stdlib" JULIA_SESSION_STORE=0
J="$JT/julia --startup-file=no"; PLAIN="$R/julia-vanilla/julia --startup-file=no"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $LIB rev-parse --short HEAD)$(git -C $LIB diff --quiet HEAD || echo +dirty), sources $(git -C $H rev-parse --short HEAD)"; }
# comp's packages with this library
comp_work() { WC=$S/comp-work; if ! [ -d $WC/env-real ]; then mkdir -p $WC; cp -r $W/turn-comp-work-turn/. $WC/; find $WC -name "*.toml" | xargs sed -i "s#[^\"]*wt/turn-tw#$(realpath $LIB)#g; s#[^\"]*wt/turn-exp/#$(realpath $ROOT/experiments)/#g"; fi; export WC JULIA_LOAD_PATH="@:$WC/env-real:@stdlib"; }
