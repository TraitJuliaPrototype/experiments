# m510: the tree, the library (read only) and a depot per tree
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
JT=$R/wt/${TREE:-m510-julia}; LIB=${LIB:-$R/wt/m510-tw}; ARM=$(basename $JT)
mkdir -p $R/wt/m510-depot/$ARM $H/logs
export JULIA_DEPOT_PATH=$R/wt/m510-depot/$ARM:$R/.julia-depot:
J="$JT/julia --startup-file=no --project=$LIB"
case $ARM in m440r-julia2) L=base;; m510-julia) L=fix;; *) L=$ARM;; esac
[ -n "${LABEL:-}" ] && L=$LABEL
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $ARM $(git -C $JT rev-parse --short HEAD)$(git -C $JT diff --quiet || echo '+dirty'), TraitWorld $(git -C $LIB rev-parse --short HEAD)"; }
tmpd() { mkdir -p $R/wt/m510-tmp; mktemp -d -p $R/wt/m510-tmp; } # (kept: the scripts remove nothing)
