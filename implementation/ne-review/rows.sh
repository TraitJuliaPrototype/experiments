#!/bin/bash
# The review's rows (rows/, the corpus's format) through the corpus runner of ne2 (`../ne2/corpus.jl`): the bounds engine
# (JULIA_TW_ENGINE=bounds) and, as a control, the present engine; on the ne3 builds.
#     tools-local/onnode.sh -c 4 -t 0:40:00 -m 16G -- bash wt/ne-review-exp/implementation/ne-review/rows.sh <label>
set -u
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1
label=$1; shift
export JULIA_DEPOT_PATH=$R/wt/ne-review-depot:$R/wt/ne3-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
ulimit -c 0; ulimit -v 16000000
J="$R/wt/ne3-julia/julia --startup-file=no"
cd $H/../ne2
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $R/wt/ne3-julia rev-parse --short HEAD), TraitWorld $(git -C $R/wt/ne3-tw rev-parse --short HEAD)$(git -C $R/wt/ne3-tw diff --quiet || echo '+dirty')"
  echo "=== the bounds engine"
  JULIA_TW_ENGINE=bounds CORPUS_DIR=$H/rows timeout 900 nice -n 10 $J --project=$R/wt/ne3-tw corpus.jl -v
  echo "=== the present engine (a control)"
  CORPUS_DIR=$H/rows timeout 1500 nice -n 10 $J --project=$R/wt/ne3-tw corpus.jl -v
  echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } 2>&1 | grep -v "Detected access to binding\|Julia 1.12 has introduced\|may malfunction under Revise\|will error in future versions\|Add an appropriate .invokelatest\|To make this warning an error" | tee "$H/logs/rows-$label.log"
