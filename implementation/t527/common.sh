# t527: the tree, the library (read only) and a depot per tree
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
JT=$R/${TREE:-wt/t527-julia}; LIB=$R/${LIB:-wt/t527-tw}; ARM=$(basename $JT)
case $ARM in m510r-julia) L=base;; t527-julia) L=fix;; julia-vanilla) L=vanilla;; *) L=$ARM;; esac
[ -n "${LABEL:-}" ] && L=$LABEL
mkdir -p $R/${DEP:-wt/t527-depot}/$ARM $H/logs
export JULIA_DEPOT_PATH=$R/${DEP:-wt/t527-depot}/$ARM:$R/.julia-depot:
J="$JT/julia --startup-file=no"; [ $L = vanilla ] || J="$J --project=$LIB"
header() { echo "node $(hostname -s), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $ARM $(git -C $JT rev-parse --short HEAD)$(git -C $JT diff --quiet || echo '+dirty'), TraitWorld $(git -C $LIB rev-parse --short HEAD)$(git -C $LIB diff --quiet || echo '+dirty')"; }
