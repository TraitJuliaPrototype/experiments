# rec: the trees and a depot of its own per tree. JB: base julia 308e704cce (wt/chk4-julia) with TraitWorld unified d6c1e96 (wt/rec-base-tw), JS: the stage (wt/rec-julia, wt/rec-tw), JV: v1.13.2.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
JB=$R/wt/chk4-julia JS=$R/wt/rec-julia JV=$R/julia-vanilla; W=$R/wt/rec-work; export JULIA_NUM_THREADS=1 JULIA_PKG_PRECOMPILE_AUTO=0 JULIA_PKG_OFFLINE=true TW_ROOT=$R
tree() { A=$1; case $1 in base) T=$JB; L=$R/wt/rec-base-tw;; stage) T=$JS; L=$R/wt/rec-tw;; vanilla) T=$JV;; esac; export JULIA_DEPOT_PATH=$R/wt/rec-depot/$1:$R/.julia-depot:; mkdir -p $R/wt/rec-depot/$1; J="$T/julia --startup-file=no"; }
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), base $(git -C $JB log -1 --format=%h), stage $(git -C $JS log -1 --format=%h)$(git -C $JS diff --quiet HEAD || echo +dirty), library $(git -C $R/wt/rec-base-tw log -1 --format=%h) and $(git -C $R/wt/rec-tw log -1 --format=%h), vanilla $($JV/julia --version | cut -d' ' -f3)"; }
# pk ports|comp : the project and the load path of a set of packages, after `tree`
pk() { if [ $1 = ports ]; then P=$W/env-$A/ports; export JULIA_LOAD_PATH="@:@stdlib"; else P=$W/env-$A/comp/typed; export JULIA_LOAD_PATH="@:$H/../ne10/prefs-on:$W/env-$A/comp/env-real:@stdlib"; fi; }
