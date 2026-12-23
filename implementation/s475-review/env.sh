# sourced by the review's scripts: the trees, and one depot per build. base = `next` 377500eb5a, fix = the stage 8c3d0db29b,
# mine = the review's branch, trial = the merge with m510, m510 = m510-review alone, vanilla = v1.13.2
[ "$(hostname -s)" = csp14c08 ] && { echo "csp14c08 is not to be used: run again"; exit 75; }
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=${TW_ROOT:-/p/projects/coen/julia-trait-bound}
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true
tree() { case $1 in base) echo $R/wt/m391r-julia ;; fix) echo $R/wt/s475-julia ;; mine) echo $R/wt/s475r-julia ;; trial) echo $R/wt/s475r-julia2 ;; m510) echo $R/wt/m510r-julia ;; vanilla) echo $R/julia-vanilla ;; esac; }
LIB=${LIB:-$R/wt/m391r-tw}
use() { DEP=$R/wt/s475r-depot-$1; mkdir -p $DEP/pkgs $DEP/out; ln -sfn $LIB $DEP/pkgs/TraitWorld; J=$(tree $1)/julia
  export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib; }
head_() { echo "julia $1 $(git -C $(tree $1) log -1 --format=%h)$(git -C $(tree $1) diff --quiet HEAD || echo +dirty), library $(git -C $LIB log -1 --format=%h), $(date -Is) $(hostname)"; }
