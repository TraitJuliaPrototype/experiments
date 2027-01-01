# on a node: run.sh <tag> <cache|nocache> <workload...>
set -u
R=/p/projects/coen/julia-trait-bound; S=/p/tmp/$USER/tw/ucount; D=$R/wt/ucount-exp/implementation/ucount
export JULIA_DEPOT_PATH=$S/depot:$R/.julia-depot: JULIA_PKG_GC_AUTO=false UDIR=$D JULIA_PKG_OFFLINE=true
export JULIA_NUM_PRECOMPILE_TASKS=${SLURM_CPUS_PER_TASK:-4}
unset JULIA_CPU_THREADS
mode=$1; shift
sfx=; [ $mode = nowl ] && sfx=-nowl
flag=(); [ $mode = nocache ] && flag=(--compiled-modules=no)
for w in "$@"; do
  env=$S/env$sfx; case $w in e_*) env=$S/env-ode$sfx;; esac
  export SCR=$S/scr/$mode-$w; mkdir -p $SCR $S/rows $D/logs/$mode
  { echo "# $($R/julia-vanilla/julia --version), $mode, $w, node $(hostname), $(date -Is)"
    ulimit -c 0
    SECONDS=0
    timeout 1500 $R/julia-vanilla/julia ${flag[@]+"${flag[@]}"} --project=$env --startup-file=no -L $D/walk.jl $D/main.jl $D/$w.jl $S/rows/$mode-$w.tsv
    echo "exit $? after ${SECONDS}s"; } > $D/logs/$mode/$w.log 2>&1
done
