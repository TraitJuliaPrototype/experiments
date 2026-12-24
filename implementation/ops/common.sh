# ops: the trees and the setting. JT: our julia (before: wt/ftb-julia2; after: wt/ops-julia2), LIB: TraitWorld (before: wt/chk1-snap; after: wt/ops-tw).
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JT=$(cd ${JT:-$R/wt/ftb-julia2} && pwd) LIB=$(cd ${LIB:-$R/wt/chk1-snap} && pwd) JV=$R/julia-vanilla
export JULIA_PKG_OFFLINE=true JULIA_NUM_THREADS=1 JULIA_PKG_PRECOMPILE_AUTO=0 LOGS=$H/logs
TAG=$(basename $JT)-$(basename $LIB)-${SETTING:-on}; DEPOT=$R/wt/ops-depot/$TAG; mkdir -p $DEPOT
export JULIA_DEPOT_PATH=$DEPOT:$R/.julia-depot:
J="$JT/julia --startup-file=no"; NE=$H/../ne10
if [ "${SETTING:-on}" = on ]; then export JULIA_LOAD_PATH="@:$NE/prefs-on:@stdlib"; else export JULIA_LOAD_PATH="@:@stdlib"; fi
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), sources $(git -C $H rev-parse --short HEAD)$(git -C $H diff --quiet HEAD -- . ':!logs' || echo '+dirty'), julia $(basename $JT) $(git -C $JT log -1 --format=%h), TraitWorld $(basename $LIB) $(git -C $LIB log -1 --format=%h)$(git -C $LIB diff --quiet HEAD -- src || echo '+dirty'), engine ${SETTING:-on}"; }
