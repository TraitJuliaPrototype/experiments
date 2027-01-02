# review of `open`: my arms. A=open: the stage (wt/noread-root, TraitWorld a4800b6); A=merged: before it (wt/result-root, ec2d7dd). A=fix: a copy of the stage in scratch with the repairs tried here (repairs.diff). Depots and scratch in /p/tmp/$USER/tw/openrev
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$H/../..; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
S=/p/tmp/$USER/tw/openrev; export A=${A:-open} JULIA_PKG_OFFLINE=true TMPDIR=$S/tmp; mkdir -p $TMPDIR $H/logs
JT=$W/result-julia; case $A in fix) ROOT=$S/fix ;; merged) ROOT=$W/result-root ;; open) ROOT=$W/noread-root ;; esac; export JT ROOT TW_ROOT=$ROOT LIB=$ROOT/TraitWorld WORK=$ROOT/work
export JULIA_DEPOT_PATH=${DEPOT:-$S/depot-$A}:$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}
export JULIA_LOAD_PATH="@:@stdlib"
J="$JT/julia --startup-file=no"; export JULIA_SESSION_STORE=${STORE:-0}
header() { echo "node $(hostname), $(date -Is), $A: julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $LIB rev-parse --short HEAD)$(git -C $LIB diff --quiet HEAD || echo +dirty)"; }
