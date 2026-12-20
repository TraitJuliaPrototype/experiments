#!/bin/bash
# tools-local/onnode.sh -c 4 -t 0:30:00 -m 24G -- wt/ne2-exp/implementation/ne2/hang.sh <label> <seconds> [name nargs] [all]
set -u
R=$(cd "$(dirname "$0")/../../../.." && pwd)
D=$(cd "$(dirname "$0")" && pwd)
label=$1; shift
export JULIA_DEPOT_PATH=$R/wt/ne2-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true FTA2_TRACE=${FTA2_TRACE:-1} FTA2_PROGRESS=1
ulimit -c 0; ulimit -v 24000000
cd "$D"
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), TraitWorld $(git -C $R/wt/ne2-tw rev-parse --short HEAD)$(git -C $R/wt/ne2-tw diff --quiet || echo '+dirty')"
  timeout -s QUIT ${QUIT_AFTER:-2400} nice -n 10 $R/julia-next/julia --startup-file=no --threads=1,1 --project=$D/env hang.jl "$@"; } > "$D/logs/hang-$label.log" 2>&1
echo "exit $?"
