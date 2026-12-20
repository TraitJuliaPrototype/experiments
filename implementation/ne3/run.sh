#!/bin/bash
# E-657: the bounds engine's verdicts on the ne3 builds, as E-650 and E-651 (../ne2/run.sh): the corpus through the engine
# (the must-refuse rows and fta2's rows), and TableCore's and ODECore's entries (../ne2/cores.jl).
#     tools-local/onnode.sh -c 4 -t 0:50:00 -m 24G -- wt/ne3-exp/implementation/ne3/run.sh <label> corpus|cores [parts...]
set -u
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1
label=$1; what=$2; shift 2
export JULIA_DEPOT_PATH=$R/wt/ne3-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
ulimit -c 0; ulimit -v 24000000
J="$R/wt/ne3-julia/julia --startup-file=no"; E=$H/../ne2
cd "$E"
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $R/wt/ne3-julia rev-parse --short HEAD), TraitWorld $(git -C $R/wt/ne3-tw rev-parse --short HEAD)$(git -C $R/wt/ne3-tw diff --quiet || echo '+dirty')"
  if [ "$what" = corpus ]; then
    JULIA_TW_ENGINE=bounds CORPUS_DIR=$H/../must-refuse/rows timeout 1800 nice -n 10 $J --project=$R/wt/ne3-tw corpus.jl -v "$@"
    JULIA_TW_ENGINE=bounds CORPUS_DIR=$H/../fta2/rows timeout 600 nice -n 10 $J --project=$R/wt/ne3-tw corpus.jl -v
  else
    timeout 2000 nice -n 10 $J --project=$H/env cores.jl $R/TraitTables/src/TableCore.jl "$@"
  fi; } 2>&1 | tee "$H/logs/$what-$label.log"
