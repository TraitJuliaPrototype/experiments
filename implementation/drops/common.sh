# drops: the trees and the setting. A=base: julia 580bb7066a (wt/keep-julia, read only; the logs *-base.log dated before 15:20 of 2026-12-25
# are of wt/ends-julia, f62ad2edb9, with TraitWorld 1a8859d); A=stage: wt/drops-julia. P=main: library (wt/keep-tw, 5df2936) and ports as merged (wt/drops-root);
# P=ode: the branches `ode` of the library (4dedaf4) and the port (ee63f2c), read only. A depot per pair of them.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export A=${A:-stage} P=${P:-main} JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/drops-tmp; mkdir -p $TMPDIR $H/logs
case $A in base) JT=$R/wt/keep-julia ;; stage) JT=$R/wt/drops-julia ;; *) JT=$R/wt/$A ;; esac; JT=${JTREE:-$JT}; [ $A = base ] && BUILD=${BUILD:-keep}
case $P in main) ROOT=$R/wt/drops-root ;; ode) ROOT=$R/wt/ode-root ;; esac; export ROOT TW_ROOT=$ROOT LIB=$ROOT/TraitWorld; WORK=$ROOT/work
export JULIA_DEPOT_PATH=${DEPOT:-$R/wt/drops-depot/$A-$P${BUILD:+-$BUILD}}:$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}
J="$JT/julia --startup-file=no"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $A $(git -C $JT log -1 --format=%h)$(git -C $JT diff --quiet HEAD || echo +dirty), TraitWorld $(git -C $LIB log -1 --format=%h), TraitDifferentialEquations $(git -C $ROOT/TraitDifferentialEquations log -1 --format=%h)"; }
