# wrap: the trees and the setting. A=base: julia `next` f8d7124bbc (wt/tjoin-julia, read only). A=wrap: the stage's julia. A=before: julia a7867d742d, before `tjoin` (wt/opt-julia, read only). A=plain: v1.13.2. The library: TraitWorld `unified` eee5c84 (wt/tjoin-tw, read only).
# Depots and scratch are in /p/tmp (not backed up).
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
S=/p/tmp/$USER/tw/wrap; SRC=$H; export A=${A:-wrap} JULIA_PKG_OFFLINE=true TMPDIR=$S/tmp; mkdir -p $TMPDIR $H/logs
case $A in before) JT=$W/opt-julia ;; base) JT=$W/tjoin-julia ;; plain) JT=$R/julia-vanilla ;; wrap) JT=$W/wrap-julia ;; esac; export JT LIB=${LIB:-$W/tjoin-tw} ROOT=$W/wrap-root
export JULIA_DEPOT_PATH=$S/depot-$A-$(git -C $JT rev-parse --short=7 HEAD):$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}
J="$JT/julia --startup-file=no"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), $A: julia $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet HEAD || echo +dirty), TraitWorld $(git -C $LIB rev-parse --short HEAD), sources $(git -C $SRC rev-parse --short HEAD)"; }
