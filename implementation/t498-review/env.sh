# sourced by the review's scripts: use <base|fix> sets the library's tree and the depot; julia is `next` 0086605708
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] || [ "$R" = "$H" ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true TW_ROOT=$R JULIA_NUM_PRECOMPILE_TASKS=${SLURM_CPUS_PER_TASK:-2}
JT=$R/wt/m368-julia; J=$JT/julia
lib() { case $1 in base) echo $R/wt/t498-tw-base ;; fix) echo $R/wt/t498-tw ;; new) echo $R/wt/t498r-tw ;; esac; }
use() { LIB=$(lib $1); DEP=$R/wt/t498r-depot-$1${TAG:-}; mkdir -p $DEP/pkgs; ln -sfn $LIB $DEP/pkgs/TraitWorld
  export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: ; unset JULIA_LOAD_PATH; }
head_() { echo "# julia $(git -C $JT log -1 --format=%h), library $1 $(git -C $LIB log -1 --format=%h)$(git -C $LIB diff --quiet HEAD || echo +dirty), $(date -Is) $(hostname)"; }
