# from the review of t561 (../../t561-review on its branch): TREE=<tree under the workspace>, LIB, LABEL for the logs; a depot per tree
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
JT=$R/${TREE:-wt/t561-julia}; LIB=$R/${LIB:-wt/s550-tw}; ARM=$(basename $JT)$LABEL
export JULIA_DEPOT_PATH=$R/wt/t561-depot/rv/$(basename $JT):$R/.julia-depot:; mkdir -p $R/wt/t561-depot/rv/$(basename $JT) $H/logs
J="$JT/julia --startup-file=no --project=$LIB"
header() { echo "node $(hostname -s), $(date -Is), julia $ARM $(git -C $JT rev-parse --short HEAD), TraitWorld $(git -C $LIB rev-parse --short HEAD)"; }
export J R H JT LIB
