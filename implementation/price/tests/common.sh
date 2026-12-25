# The random programs of stages `ends` and `drops`, unchanged (symbolic links), on this stage's build. Their own common.sh writes into those stages' trees; this one
# gives them wt/price-julia, the library of wt/price-root and logs here.   A=stage (wt/price-julia) or the name of a tree
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export A=${A:-stage} JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0 TMPDIR=$R/wt/price-tmp/tests TW_ROOT=$R/wt/price-root; mkdir -p $TMPDIR $H/logs
case $A in base) JT=$R/wt/drops-julia ;; stage) JT=$R/wt/price-julia ;; *) JT=$R/wt/$A ;; esac; ROOT=$TW_ROOT; export ROOT; LIB=$ROOT/TraitWorld
export JULIA_DEPOT_PATH=${DEPOT:-$R/wt/price-depot/tests-$A}:$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}
J="$JT/julia --startup-file=no --project=$LIB"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $A $(git -C $JT log -1 --format=%h)$(git -C $JT diff --quiet HEAD || echo +dirty), TraitWorld $(git -C $LIB log -1 --format=%h)"; }
