#!/bin/bash
# the gates n160 and n175: onnode.sh -c 4 -t 20:00 -m 24G -- bash .../gates.sh <julia tree> <label>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$H/../../../.." && pwd); source $R/env.sh > /dev/null 2>&1; ulimit -c 0
JT=$(cd "$1" && pwd); L=$2; export JULIA_DEPOT_PATH=$R/wt/m384r-depot/gates-$L:$R/.julia-depot: JULIA_PKG_OFFLINE=true
{ echo "node $(hostname), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $R/TraitWorld rev-parse --short HEAD)"
  for g in ${GATES:-n175_trimmed_shared_empty_memory n160_pruned_instances_layout}; do $JT/usr/bin/julia --startup-file=no --project=$R/TraitWorld $H/../gates/$g.jl 2>&1 | cut -c1-240; echo "exit ${PIPESTATUS[0]}"; done; } > $H/logs/gates-$L${GATES:+-n175}.log 2>&1
