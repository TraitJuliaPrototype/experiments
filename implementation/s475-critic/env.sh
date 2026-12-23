# sourced by the review's scripts: the trees, and one depot per build, the review's own. `use base` is `next` without the
# rule (julia 377500eb5a), `use fix` the stage s475 (8c3d0db29b), `use vanilla` plain Julia v1.13.2. Nothing is written
# into the stage's trees or depots.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=${TW_ROOT:-/p/projects/coen/julia-trait-bound}
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true
# the node csp14c08 has no /home (session note 2026-12-22): no run there
[ "$(hostname -s)" = csp14c08 ] && { echo "on csp14c08: run again" >&2; exit 75; }
tree() { case $1 in base) echo $R/wt/m391r-julia ;; fix) echo $R/wt/s475-julia ;; vanilla) echo $R/julia-vanilla ;; esac; }
LIB=${LIB:-$R/wt/m391r-tw}
use() { DEP=$R/wt/s475c-depot-$1; mkdir -p $DEP/pkgs $DEP/out; J=$(tree $1)/julia
  if [ $1 = vanilla ]; then export JULIA_DEPOT_PATH=$DEP: JULIA_LOAD_PATH=@stdlib
  else ln -sfn $LIB $DEP/pkgs/TraitWorld; export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib; fi; }
head_() { echo "julia $1 $(git -C $(tree $1) log -1 --format=%h)$(git -C $(tree $1) diff --quiet HEAD || echo +dirty), library $(git -C $LIB log -1 --format=%h), $(date -Is) $(hostname -s)"; }
