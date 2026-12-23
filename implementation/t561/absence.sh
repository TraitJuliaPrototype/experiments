#!/bin/bash
# t561: absence.jl in a session and through images, on a tree.    TREE=wt/<tree> absence.sh <label>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
JT=$R/${TREE:-wt/t561-julia}; LIB=$R/${LIB:-wt/b5s1-tw}; mkdir -p $R/wt/t561-depot; D=$(mktemp -d -p $R/wt/t561-depot); trap 'rm -rf $D' EXIT
export JULIA_DEPOT_PATH=$D/depot:$R/wt/t561-depot:$R/.julia-depot: JULIA_LOAD_PATH="@:$D/pkgs:@stdlib"; j="$JT/julia --startup-file=no --project=$LIB"
{ echo "node $(hostname -s), $(date -Is), julia $(git -C $JT rev-parse --short HEAD)$(git -C $JT diff --quiet || echo '+dirty'), TraitWorld $(git -C $LIB rev-parse --short HEAD)"
  $j $H/absence.jl session 2>&1 | grep -v "Warning: @implement\|^└ @"
  $j $H/absence.jl write $D/pkgs; $j -e 'using AbsT, AbsU, AbsV; using AbsJ' 2>&1 | grep "ERROR"
  for k in "AbsU late" "AbsU AbsJ" "AbsJ AbsU" "AbsU AbsV late" "AbsU late AbsV" "AbsU AbsJ AbsV" "AbsU"; do $j $H/absence.jl images $k 2>&1 | grep -v "Warning: @implement\|^└ @"; done
} > $H/logs/absence-$1.log 2>&1; cut -c1-250 $H/logs/absence-$1.log
