# ne8b: the trees and the setting (as ../ne8-review/common.sh). JT: the julia tree (default wt/w352-julia); LIB: TraitWorld.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1
export JULIA_PKG_OFFLINE=true
JT=${JT:-$R/wt/w352-julia}; LIB=${LIB:-$R/wt/ne8b-tw}
J="$JT/julia --startup-file=no"
DB=${DB:-$R/wt/ne8b-depot}
ARM=$(basename $JT)-$(basename $LIB)-${SETTING:-on}
DEPOT=$DB/lib-$ARM; mkdir -p $DEPOT
export JULIA_DEPOT_PATH=$DEPOT:$R/.julia-depot:
if [ "${SETTING:-on}" = on ]; then export JULIA_LOAD_PATH="@:$H/prefs-on:@stdlib"; else export JULIA_LOAD_PATH="@:@stdlib"; fi
ulimit -c 0
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(basename $JT) $(git -C $JT rev-parse --short HEAD), TraitWorld $(basename $LIB) $(git -C $LIB rev-parse --short HEAD)$(git -C $LIB diff --quiet || echo '+dirty'), setting ${SETTING:-on}"; }
