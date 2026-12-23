# sourced by the stage's scripts: use <base|fix> sets the library's tree, the depot and julia
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] || [ "$R" = "$H" ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true TW_ROOT=$R JULIA_NUM_PRECOMPILE_TASKS=${SLURM_CPUS_PER_TASK:-2}
JT=$R/wt/m424-julia; J=$JT/julia
lib() { case $1 in base) echo $R/wt/t498-tw-base ;; fix) echo ${FIX:-$R/wt/t498-tw} ;; esac; }
use() { LIB=$(lib $1); DEP=$R/wt/t498-depot-$1; mkdir -p $DEP/pkgs $DEP/env; ln -sfn $LIB $DEP/pkgs/TraitWorld
  export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: ; unset JULIA_LOAD_PATH; }
# an installed environment of the workspace with this library in its place (made in the depot, outside the repositories):
# demo (the demonstrators, CairoMakie, Distributions, ...), forks (DataFrames, CSV, ...), nd (Graphs, NetworkDynamics)
envdir() { local s; case $1 in demo) s=$R/experiments/implementation/w156/env_demo ;; *) s=$R/experiments/tools/oracles/env/$1 ;; esac
  [ -f $DEP/env/$1/Project.toml ] || python3 -I $R/experiments/implementation/w159/mkenv.py $s $DEP/env/$1 $R/TraitWorld=$LIB > /dev/null; echo $DEP/env/$1; }
head_() { echo "# julia $(git -C $JT log -1 --format=%h), library $1 $(git -C $LIB log -1 --format=%h)$(git -C $LIB diff --quiet HEAD || echo +dirty), $(date -Is) $(hostname)"; }
