# ord-review: the trees (all read only) and a depot of its own per tree. JB: base 989ee30f56, JS: the stage 17dce5bbe1, JV: v1.13.2.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
JB=$R/wt/ftb-julia2 JS=$R/wt/ord-julia JV=$R/julia-vanilla; W=$R/wt/ordr-work; export JULIA_NUM_THREADS=1 JULIA_PKG_PRECOMPILE_AUTO=0 JULIA_PKG_OFFLINE=true TW_ROOT=$R
tree() { case $1 in base) T=$JB;; stage) T=$JS;; vanilla) T=$JV;; esac; export JULIA_DEPOT_PATH=$R/wt/ordr-depot/$1:$R/.julia-depot:; mkdir -p $R/wt/ordr-depot/$1; J="$T/julia --startup-file=no"; }
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), base $(git -C $JB log -1 --format=%h), stage $(git -C $JS log -1 --format=%h), vanilla $($JV/julia --version | cut -d' ' -f3)"; }
