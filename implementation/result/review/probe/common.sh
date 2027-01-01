# Review of `result` (E-1025): the trees under review are read-only; everything short-lived is in $U (/p/tmp).     A=result|base|vanilla
D=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); L=${L:-$D/../logs}; R=/p/projects/coen/julia-trait-bound; U=${U:-/p/tmp/$USER/tw/resrev}; source $R/env.sh > /dev/null 2>&1; ulimit -c 0; A=${A:-result}
case $A in result) JT=$R/wt/result-julia ROOT=$R/wt/result-root ;; base) JT=$R/wt/tjoin-julia ROOT=$R/wt/tjoin-root ;; vanilla) JT=$R/julia-vanilla ROOT=$R/wt/tjoin-root ;; esac
export JULIA_LOAD_PATH="@:$D/../../../comp/typed:@stdlib" JULIA_PKG_OFFLINE=true TMPDIR=$U/tmp JULIA_SESSION_STORE=0 JT ROOT TW_ROOT=$ROOT JULIA_DEPOT_PATH=$U/depot-$A:$R/.julia-depot:; mkdir -p $TMPDIR $L
J="$JT/julia --startup-file=no"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $ROOT/TraitWorld rev-parse --short HEAD)"; }
