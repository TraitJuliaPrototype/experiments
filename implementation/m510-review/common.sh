# m510-review: the tree, the library (read only) and a depot per tree
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
[ "$(hostname -s)" = csp14c08 ] && { echo "csp14c08: run again"; exit 75; }
export JULIA_PKG_OFFLINE=true
JT=$R/wt/${TREE:-m510r-julia}; LIB=${LIB:-$R/wt/m391r-tw}; ARM=$(basename $JT)
mkdir -p $R/wt/m510r-depot/$ARM $H/logs
export JULIA_DEPOT_PATH=$R/wt/m510r-depot/$ARM:$R/.julia-depot:
J="$JT/julia --startup-file=no --project=$LIB"
case $ARM in m391r-julia) L=next;; m510-julia) L=m510;; m510r-julia) L=merge;; m440r-julia2) L=base;; *) L=$ARM;; esac
[ -n "${LABEL:-}" ] && L=$LABEL
header() { echo "node $(hostname -s), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $ARM $(git -C $JT rev-parse --short HEAD)$(git -C $JT diff --quiet || echo '+dirty'), TraitWorld $(git -C $LIB rev-parse --short HEAD)"; }
tmpd() { mkdir -p $R/wt/m510r-tmp; mktemp -d -p $R/wt/m510r-tmp; }
