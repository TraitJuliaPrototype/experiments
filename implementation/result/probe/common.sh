# result (E-1020): the trees and the setting; everything short-lived is in $U (/p/tmp).   JT: the julia tree (default the stage; the base is tjoin-julia with ROOT=$R/wt/tjoin-root)
D=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); S=$(dirname $D); L=$S/logs; R=/p/projects/coen/julia-trait-bound; U=/p/tmp/$USER/tw/result; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TMPDIR=$U/tmp JULIA_SESSION_STORE=0 JT=${JT:-$R/wt/result-julia} ROOT=${ROOT:-$R/wt/result-root}; mkdir -p $TMPDIR $L
export TW_ROOT=$ROOT JULIA_DEPOT_PATH=${DEPOT:-$U/depot-$(basename $JT)}:$R/.julia-depot:
J="$JT/julia --startup-file=no"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet HEAD || echo +dirty), TraitWorld $(git -C $ROOT/TraitWorld rev-parse --short HEAD)$(git -C $ROOT/TraitWorld diff --quiet HEAD || echo +dirty), $(for p in TraitTables TraitCSV TraitMakie TraitDifferentialEquations; do echo -n "$p $(git -C $ROOT/$p rev-parse --short HEAD)$(git -C $ROOT/$p diff --quiet HEAD || echo +dirty) "; done)"; }
