#!/bin/bash
# Gate n160 on a tree: tools-local/onnode.sh -c 4 -t 40:00 -m 24G -- bash wt/m384-exp/implementation/m384/gate.sh <julia tree> <label>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$H/../../../.." && pwd); source $R/env.sh > /dev/null 2>&1; ulimit -c 0
JT=$(cd "$1" && pwd); export JULIA_DEPOT_PATH=$R/wt/m384-depot-gate-$2:$R/.julia-depot:
{ echo "node $(hostname), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet || echo +dirty), TraitWorld $(git -C $R/TraitWorld rev-parse --short HEAD)"
  $JT/usr/bin/julia --startup-file=no --project=$R/TraitWorld $H/../gates/n160_pruned_instances_layout.jl; echo "exit $?"; } > $H/logs/n160-$2.log 2>&1
