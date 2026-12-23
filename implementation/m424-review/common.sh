# m424-review: the tree, the library (read only) and the review's own depot
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
JT=${JT:-$R/wt/m424-julia}; LIB=${LIB:-$R/wt/ne8b-tw}; ARM=$(basename $JT)
DEPOT=${DEPOTS:-$R/wt/m424r-depot}/$ARM; mkdir -p $DEPOT $H/logs
export JULIA_DEPOT_PATH=$DEPOT:$R/.julia-depot:
J="$JT/julia --startup-file=no --project=$LIB"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $ARM $(git -C $JT rev-parse --short HEAD)$(git -C $JT diff --quiet || echo '+dirty'), TraitWorld $(git -C $LIB rev-parse --short HEAD)"; }
