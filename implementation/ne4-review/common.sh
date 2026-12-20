# The review of ne4: the trees and the setting, sourced by the scripts of this directory (as ../ne4/common.sh, with the
# reviewer's own trees: TraitWorld wt/ne4r-tw at ne4 b5083c6, the depot wt/ne4r-depot; julia wt/ne3-julia read only).
# SETTING=on (the default) stacks prefs-on/ on the load path (the engine compiled in); SETTING=off is the library as
# users get it.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1
export JULIA_PKG_OFFLINE=true
JT=$R/wt/ne3-julia; LIB=${LIB:-$R/wt/ne4r-tw}
J="$JT/julia --startup-file=no"
DEPOT=${DEPOT:-$R/wt/ne4r-depot}
export JULIA_DEPOT_PATH=$DEPOT:$R/.julia-depot:
if [ "${SETTING:-on}" = on ]; then export JULIA_LOAD_PATH="@:$H/prefs-on:@stdlib"; else export JULIA_LOAD_PATH="@:@stdlib"; fi
ulimit -c 0
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short HEAD), TraitWorld $(git -C $LIB rev-parse --short HEAD)$(git -C $LIB diff --quiet || echo '+dirty'), setting ${SETTING:-on}"; }
filt() { grep -v "Detected access to binding\|Julia 1.12 has introduced\|may malfunction under Revise\|will error in future versions\|Add an appropriate .invokelatest\|To make this warning an error"; }
