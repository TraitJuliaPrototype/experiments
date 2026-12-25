# ends: the trees, the library (read only) and a depot per tree. base: rec-julia fcec20aeef; stage: ends-julia; vanilla: v1.13.2
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/ends-tmp TW_ROOT=$R/wt/ends-root; mkdir -p $TMPDIR
A=${A:-stage}; case $A in base) JT=$R/wt/rec-julia; LIB=$R/TraitWorld;; stage) JT=$R/wt/ends-julia; LIB=$R/wt/ends-tw;; drops-julia) JT=$R/wt/drops-julia; LIB=$R/wt/keep-tw;; vanilla) JT=$R/julia-vanilla; LIB=;; *) JT=$R/wt/$A; LIB=$R/wt/ends-tw;; esac
export JULIA_DEPOT_PATH=$R/wt/ends-depot/$A:$R/.julia-depot:; mkdir -p $R/wt/ends-depot/$A $H/logs
J="$JT/julia --startup-file=no ${LIB:+--project=$LIB}"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $A $(git -C $JT log -1 --format=%h)$(git -C $JT diff --quiet HEAD || echo +dirty)${LIB:+, TraitWorld $(git -C $LIB log -1 --format=%h)$(git -C $LIB diff --quiet HEAD || echo +dirty)}"; }
