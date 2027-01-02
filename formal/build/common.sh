# formal (E-1027): the setting of the runs on the build. Sourced by run.sh. Julia `next` in wt/wrap-julia, the library in wt/tjoin-tw, both read-only; JT, LIB, FORMAL_TMP and LOGS name others (`implementation/open/formal.sh`).
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
JT=${JT:-$W/${JULIATREE:-wrap-julia}}; LIB=${LIB:-$W/tjoin-tw}; S=${FORMAL_TMP:-/p/tmp/$USER/tw/formal}; mkdir -p $S/tmp $S/depot ${LOGS:=$H/logs}
export TMPDIR=$S/tmp JULIA_SESSION_STORE=0 JULIA_PKG_OFFLINE=true JULIA_DEPOT_PATH=$S/depot:$R/.julia-depot:
J="$JT/julia --startup-file=no --project=$LIB"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $LIB rev-parse --short HEAD)$(git -C $LIB diff --quiet HEAD || echo +dirty)"; }
