#!/bin/bash
# E-645: run move 2's probe on a compute node.
#     tools-local/onnode.sh -c 4 -t 0:30:00 -m 16G -- wt/fta2-exp/implementation/fta2/probe.sh <label> [rows|tablecore|cost]...
# The build: julia `w197` d5d6167518 (wt/w197-julia, read-only); TraitWorld `w198` 47e4f2b (wt/fta2-tw); TableCore from
# TraitTables e1ec1f4 (the workspace's tree, read-only); the corpus from this tree.
set -u
R=$(cd "$(dirname "$0")/../../../.." && pwd)
label=$1; shift
D=$(cd "$(dirname "$0")" && pwd)
export JULIA_DEPOT_PATH=$R/wt/fta2-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
ulimit -c 0
ulimit -v 16000000
cd "$D"
echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is)"
exec timeout 1500 nice -n 10 "$R/wt/w197-julia/julia" --startup-file=no --project="$R/wt/fta2-tw" probe.jl \
    "$R/wt/fta2-exp/implementation/must-refuse/rows" "$R/TraitTables/src/TableCore.jl" "$@" 2>&1 | tee "logs/probe-$label.log"
