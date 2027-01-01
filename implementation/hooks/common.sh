# Sourced by the scripts here. Builds (read-only), depots and the environment; all writes go to /p/tmp.
#   v = v1.13.2, n = next (f8d7124bbc, TraitWorld eee5c84), r = result (f493fafdd4, TraitWorld 2d0ddaa)
R=/p/projects/coen/julia-trait-bound
S=/p/tmp/$USER/tw/hooks
H=$R/wt/hooks-exp/implementation/hooks
L=$H/logs
ENVD=$S/env
jbin() { case $1 in v) echo $R/julia-vanilla/julia ;; n) echo $R/wt/tjoin-julia/julia ;; r) echo $R/wt/result-julia/julia ;; esac; }
twdir() { case $1 in v) echo "" ;; n) echo $R/wt/tjoin-tw ;; r) echo $R/wt/result-tw ;; esac; }
# jl <build> args...
jl() {
  local b=$1; shift; local tw=$(twdir $b)
  JULIA_DEPOT_PATH=$S/depot-$b:$S/depot:$R/.julia-depot: JULIA_LOAD_PATH="@:${tw:+$tw:}@stdlib" \
  JULIA_PKG_OFFLINE=true JULIA_PKG_GC_AUTO=false JULIA_SESSION_STORE=0 JULIA_NUM_PRECOMPILE_TASKS=${SLURM_CPUS_PER_TASK:-4} \
  JULIA_CPU_THREADS=${SLURM_CPUS_PER_TASK:-4} OPENBLAS_NUM_THREADS=1 \
  timeout ${TL:-1500} $(jbin $b) --startup-file=no --project=$ENVD "$@"
}
ulimit -c 0
