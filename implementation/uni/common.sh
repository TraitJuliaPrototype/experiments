# uni (E-1012): the trees and the setting. Everything short-lived is in $U (/p/tmp). DSET=<name>: a depot of its own for a set of runs.
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$AH/..; U=/p/tmp/$USER/tw/uni
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TMPDIR=$U/tmp JULIA_SESSION_STORE=0 JT=${JT2:-$W/memr-juliab} ROOT=$U/root LIB=${TW2:-$W/uni-tw}; mkdir -p $TMPDIR $AH/logs
export TW_ROOT=$ROOT JULIA_DEPOT_PATH=$U/depot${DSET:+-$DSET}:$R/.julia-depot: JULIA_LOAD_PATH="@:@stdlib"; mkdir -p ${JULIA_DEPOT_PATH%%:*}
J="$JT/julia --startup-file=no"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $LIB rev-parse --short HEAD)$(git -C $LIB diff --quiet HEAD || echo +dirty), TraitTables $(git -C $R/TraitTables rev-parse --short HEAD), TraitCSV $(git -C $R/TraitCSV rev-parse --short HEAD), TraitMakie $(git -C $R/TraitMakie rev-parse --short HEAD), TraitDifferentialEquations $(git -C $R/TraitDifferentialEquations rev-parse --short HEAD)"; }
