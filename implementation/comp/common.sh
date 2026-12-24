# comp: the trees and the settings. LIB: TraitWorld (default the snapshot under review), JT: our julia, JV: v1.13.2. All read only.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JT=${JT:-$R/wt/ftb-julia2} JV=${JV:-$R/julia-vanilla} LIB=$(cd ${LIB:-$R/wt/chk1-snap} && pwd)
export LOGS=${LOGS:-$H/logs}; mkdir -p $LOGS
export WORK=${WORK:-$R/wt/comp-work} DB=${DB:-$R/wt/comp-depot} JULIA_PKG_OFFLINE=true JULIA_NUM_THREADS=1 JULIA_PKG_PRECOMPILE_AUTO=0
LN=$(basename $LIB)
# arm <typed|plain|vanilla>: sets J, PROJ and the depot of one arm. The engine is on in the typed arm, by the library's preference.
arm() {
  A=$1; J="$JT/julia --startup-file=no"; [ $A = vanilla ] && J="$JV/julia --startup-file=no"
  S=plain; [ $A = typed ] && S=typed; PROJ=$WORK/env-$S; TAG=$A; [ $A = typed ] && { PROJ=$WORK/env-typed-$LN; TAG=typed-$LN; }
  export JULIA_DEPOT_PATH=$DB/$TAG${DSUF:-}:$R/.julia-depot: ; mkdir -p $DB/$TAG${DSUF:-}
  export JULIA_LOAD_PATH="@:$WORK/env-real:@stdlib"; [ $A = typed ] && [ -z "${NOENGINE:-}" ] && export JULIA_LOAD_PATH="@:$R/wt/comp-exp/implementation/ne10/prefs-on:$WORK/env-real:@stdlib"
  export J PROJ S TAG
}
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), sources $(git -C $H rev-parse --short HEAD)$(git -C $H diff --quiet HEAD -- . ':!logs' || echo '+dirty'), julia $(git -C $JT log -1 --format=%h), vanilla $($JV/julia --version | cut -d' ' -f3), TraitWorld $LN $(git -C $LIB log -1 --format=%h)"; }
