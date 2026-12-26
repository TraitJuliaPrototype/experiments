# one (E-1015): the trees and the setting. $ROOT holds the ports by `git archive` at the heads of the brief (setup.sh). Everything short-lived is in $O (/p/tmp). DSET=<name>: a depot of its own for a set of runs.
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$AH/..; O=/p/tmp/$USER/tw/one
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TMPDIR=$O/tmp JULIA_SESSION_STORE=0 JT=$W/memr-juliab ROOT=${ROOT:-$O/root} LG=${LG:-$AH/logs} LIB=$W/one-tw; mkdir -p $TMPDIR $LG
export TW_ROOT=$ROOT JULIA_DEPOT_PATH=$O/depot${DSET:+-$DSET}:$R/.julia-depot: JULIA_LOAD_PATH="@:@stdlib"; mkdir -p ${JULIA_DEPOT_PATH%%:*}
J="$JT/julia --startup-file=no"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $LIB rev-parse --short HEAD)$(git -C $LIB diff --quiet HEAD || echo +dirty), sources $(git -C $AH rev-parse --short HEAD), $(for r in TraitTables TraitCSV TraitMakie TraitDifferentialEquations; do echo -n "$r $(cat $ROOT/$r/.head) "; done)"; }
