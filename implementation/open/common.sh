# open (E-1034): the trees and the setting. A=merged: the heads before (`next` c871c0bf98, TraitWorld ec2d7dd; read only). A=open: the stage (branch `open`; the same Julia).
# Depots and scratch are in /p/tmp (not backed up). SNAP=<a root made by snap.sh>: the stage at a commit, for a long run beside the work.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$H/..; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
S=/p/tmp/$USER/tw/openfix; export A=${A:-open} JULIA_PKG_OFFLINE=true TMPDIR=$S/tmp; mkdir -p $TMPDIR $H/logs
JT=$W/result-julia; case $A in merged) ROOT=$W/result-root ;; open) ROOT=${SNAP:-$W/noread-root} ;; esac; export JT ROOT TW_ROOT=$ROOT LIB=$ROOT/TraitWorld WORK=$ROOT/work
export JULIA_DEPOT_PATH=${DEPOT:-$S/depot-$A}:$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}
export JULIA_LOAD_PATH="@:@stdlib"
J="$JT/julia --startup-file=no"; export JULIA_SESSION_STORE=${STORE:-0}
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), $A: julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $LIB rev-parse --short HEAD)$(git -C $LIB diff --quiet HEAD || echo +dirty), sources $(git -C $H rev-parse --short HEAD)"; }
# comp's packages with this stage's library
comp_work() { WC=$S/comp-work-$A; if ! [ -d $WC/env-real ]; then mkdir -p $WC; cp -r $W/turn-comp-work-turn/. $WC/; find $WC -name "*.toml" | xargs sed -i "s#[^\"]*wt/turn-tw#$(realpath $LIB)#g; s#[^\"]*wt/turn-exp/#$(realpath $ROOT/experiments)/#g"; fi; export WC JULIA_LOAD_PATH="@:$WC/env-real:@stdlib"; }
