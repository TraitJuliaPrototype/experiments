#!/bin/bash
# The bounds check's evidence (E-646 to E-648): the corpus, the cores, the cost.
#     tools-local/onnode.sh -c 4 -t 0:40:00 -m 24G -- wt/fta2-exp/implementation/ne1/run.sh <label> corpus|cores [parts...]
# julia `next` d5d6167518 (wt/w197-julia, read-only); TraitWorld `fta2` (wt/fta2-tw); ODECore through `env/`.
set -u
R=$(cd "$(dirname "$0")/../../../.." && pwd)
D=$(cd "$(dirname "$0")" && pwd)
label=$1; what=$2; shift 2
export JULIA_DEPOT_PATH=$R/wt/fta2-depot-ne1:$R/.julia-depot: JULIA_PKG_OFFLINE=true
ulimit -c 0; ulimit -v 24000000
J="$R/wt/w197-julia/julia --startup-file=no"
cd "$D"
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), TraitWorld $(git -C $R/wt/fta2-tw rev-parse --short HEAD)$(git -C $R/wt/fta2-tw diff --quiet || echo '+dirty')"
  if [ "$what" = corpus ]; then
    JULIA_TW_ENGINE=bounds CORPUS_DIR=$R/wt/fta2-exp/implementation/must-refuse/rows timeout 1800 nice -n 10 $J --project=$R/wt/fta2-tw corpus.jl -v "$@"
    JULIA_TW_ENGINE=bounds CORPUS_DIR=$R/wt/fta2-exp/implementation/fta2/rows timeout 600 nice -n 10 $J --project=$R/wt/fta2-tw corpus.jl -v
  else
    timeout 2000 nice -n 10 $J --project=$D/env cores.jl $R/TraitTables/src/TableCore.jl "$@"
  fi; } 2>&1 | tee "$D/logs/$what-$label.log"
