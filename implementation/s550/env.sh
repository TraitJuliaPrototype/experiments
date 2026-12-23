# sourced by this stage's scripts: the build, one depot per library, the stage's own. `use with` is the library with the
# report (`wt/s550-tw`), `use without` its base (b5s1), both on julia `next` 09a15b530a.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=${TW_ROOT:-/p/projects/coen/julia-trait-bound}
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true
JT=${JT:-$R/wt/s475r-julia2}; J=$JT/julia
lib() { case $1 in with) echo $R/wt/s550-tw ;; without) echo $R/wt/s550-tw-base ;; esac; }
use() { DEP=$R/wt/s550-depot-$1; mkdir -p $DEP/pkgs $DEP/out; ln -sfn $(lib $1) $DEP/pkgs/TraitWorld
  export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:$H/pkgs:@stdlib; }
head_() { echo "julia $(git -C $JT log -1 --format=%h)$(git -C $JT diff --quiet HEAD || echo +dirty), library $1 $(git -C $(lib $1) log -1 --format=%h)$(git -C $(lib $1) diff --quiet HEAD || echo +dirty), $(date -Is) $(hostname -s)"; }
