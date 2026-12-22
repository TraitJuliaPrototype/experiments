# ne8: the trees and the setting, sourced by the scripts of this directory (as ../ne6/common.sh). JT: the julia tree
# (default wt/ne5r-julia, the merge candidate: next 0d77133d45 with ne4-review's conditional_change); LIB: TraitWorld
# (default wt/ne8-tw); DEPOT: the depot. SETTING=on (the default) stacks prefs-on/ on the load path: the preference
# `bounds_engine` compiles the bounds engine in and makes it the engine of every module's end; SETTING=off is the library
# as users get it. Export SETTING before sourcing (the header reads it).
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1
export JULIA_PKG_OFFLINE=true
JT=${JT:-$R/wt/ne5r-julia}; LIB=${LIB:-$R/wt/ne8-tw}
J="$JT/julia --startup-file=no"
DEPOT=${DEPOT:-$R/wt/ne8-depot}
export JULIA_DEPOT_PATH=$DEPOT:$R/.julia-depot:
if [ "${SETTING:-on}" = on ]; then export JULIA_LOAD_PATH="@:$H/prefs-on:@stdlib"; else export JULIA_LOAD_PATH="@:@stdlib"; fi
ulimit -c 0
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short HEAD), TraitWorld $(git -C $LIB rev-parse --short HEAD)$(git -C $LIB diff --quiet || echo '+dirty'), setting ${SETTING:-on}${FTA2_CONTROL:+, FTA2_CONTROL=$FTA2_CONTROL}${RUNNER:+, runner $(basename $RUNNER)}"; }
filt() { grep -v "Detected access to binding\|Julia 1.12 has introduced\|may malfunction under Revise\|will error in future versions\|Add an appropriate .invokelatest\|To make this warning an error"; }
OWN_ERRORS='the pass raised|workload failed'     # what an error of the engine's own leaves (rows.sh, cores.sh)
