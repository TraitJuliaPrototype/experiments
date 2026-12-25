# ode: the trees and the setting. ARM=base: the library f665c26 and the port 3618806; ARM=stage. ENGINE=on (default): the bounds engine compiled in; off: what a user has.
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$AH/..
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export ARM=${ARM:-stage} ENGINE=${ENGINE:-on} JULIA_PKG_OFFLINE=true TMPDIR=$W/ode-tmp JT=${JT:-$W/rec-julia}; mkdir -p $TMPDIR $AH/logs
case $ARM in base) ROOT=$W/ode-base-root ;; *) ROOT=$W/ode-root ;; esac; ROOT=${XROOT:-$ROOT}; export ROOT; LIB=$ROOT/TraitWorld; WORK=${WORK:-$ROOT/work}
D=${DEPOT:-$W/ode-depot/$ARM-$ENGINE}; mkdir -p $D
export JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_LOAD_PATH="@:@stdlib"; [ $ENGINE = on ] && export JULIA_LOAD_PATH="@:$I/ne8b/prefs-on:@stdlib"
J="$JT/julia --startup-file=no"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), arm $ARM, engine $ENGINE, julia $(git -C $JT rev-parse --short HEAD), TraitWorld $(git -C $LIB rev-parse --short HEAD)$(git -C $LIB diff --quiet HEAD || echo +dirty), TraitDifferentialEquations $(git -C $ROOT/TraitDifferentialEquations rev-parse --short HEAD)$(git -C $ROOT/TraitDifferentialEquations diff --quiet HEAD || echo +dirty)"; }
