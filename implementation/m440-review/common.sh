# m440-review: the tree, the library (read only) and a depot per tree
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
JT=$R/wt/${TREE:-m440r-julia}; LIB=${LIB:-$R/wt/m440r-tw}; ARM=$(basename $JT)
mkdir -p $R/wt/m440r-depot/$ARM $H/logs
export JULIA_DEPOT_PATH=$R/wt/m440r-depot/$ARM:$R/.julia-depot:
J="$JT/julia --startup-file=no --project=$LIB"
case $ARM in m440r-julia2) L=fix;; m440r-julia) L=merge;; m440-julia) L=m440;; m424-julia) L=next;; m368*) L=m368;; *) L=$ARM;; esac
[ -n "${LABEL:-}" ] && L=$LABEL
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $ARM $(git -C $JT rev-parse --short HEAD)$(git -C $JT diff --quiet || echo '+dirty'), TraitWorld $(git -C $LIB rev-parse --short HEAD)"; }
