# ops-review: the trees and the setting, as ../ops/common.sh, with a depot and a scratch of its own.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JT=$(cd ${JT:-$R/wt/ops-julia2} && pwd) LIB=$(cd ${LIB:-$R/wt/ops-tw} && pwd) W=$R/wt/opsr-work
export JULIA_PKG_OFFLINE=true JULIA_NUM_THREADS=1 JULIA_PKG_PRECOMPILE_AUTO=0 LOGS=$H/logs
SETTING=${SETTING:-off}; TAG=$(basename $JT)-$(basename $LIB)-$SETTING; DEPOT=$R/wt/opsr-depot/$TAG; mkdir -p $DEPOT $W $LOGS
export JULIA_DEPOT_PATH=$DEPOT:$R/.julia-depot:
J="$JT/julia --startup-file=no ${JFLAGS:-}"; NE=$H/../ne10
if [ $SETTING = on ]; then export JULIA_LOAD_PATH="@:$NE/prefs-on:@stdlib"; else export JULIA_LOAD_PATH="@:@stdlib"; fi
header() { echo "node $(hostname), $(date -Is), julia $(basename $JT) $(git -C $JT log -1 --format=%h), TraitWorld $(basename $LIB) $(git -C $LIB log -1 --format=%h 2>/dev/null), engine $SETTING, flags ${JFLAGS:-none}"; }
