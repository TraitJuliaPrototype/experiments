# sourced by the review's scripts: the trees and one depot per build. b: next, m368, m424, merge
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] || [ "$R" = "$H" ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true
tree() { case $1 in next) echo $R/wt/w352c-julia ;; m368) echo $R/wt/m368-julia ;; m424) echo $R/wt/m424-julia ;; merge) echo $R/wt/m368r-julia ;; fix) echo $R/wt/m368r-julia2 ;; esac; }
LIB=$R/wt/m368r-tw
use() { DEP=$R/wt/m368r-depot-$1; mkdir -p $DEP/pkgs $DEP/out; ln -sfn $LIB $DEP/pkgs/TraitWorld; J=$(tree $1)/julia
  export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib; }
head_() { echo "julia $1 $(git -C $(tree $1) log -1 --format=%h)$(git -C $(tree $1) diff --quiet HEAD || echo +dirty), library $(git -C $LIB log -1 --format=%h), $(date -Is) $(hostname)"; }
