# tjoin: the trees and the setting. A=joins: the stage with inference's joins (the last commit), built apart. A=own: the base, julia 6ae09a5637 (wt/own-julia, read only). A=tjoin: the stage's julia. A=plain: v1.13.2. The library is TraitWorld 4a29fc0 in all.
# Depots and scratch are in /p/tmp (not backed up).
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
S=/p/tmp/$USER/tw/tjoin; export A=${A:-tjoin} JULIA_PKG_OFFLINE=true TMPDIR=$S/tmp; mkdir -p $TMPDIR $H/logs
case $A in own) JT=$W/own-julia ;; plain) JT=$R/julia-vanilla ;; tjoin) JT=$W/tjoin-julia ;; joins) JT=$S/joins-julia ;; esac; export JT LIB=$R/TraitWorld
export JULIA_DEPOT_PATH=$S/depot-$A-$(git -C $JT rev-parse --short=7 HEAD):$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}
J="$JT/julia --startup-file=no"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), $A: julia $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet HEAD || echo +dirty), TraitWorld $(git -C $LIB rev-parse --short HEAD), sources $(git -C $H rev-parse --short HEAD)"; }
