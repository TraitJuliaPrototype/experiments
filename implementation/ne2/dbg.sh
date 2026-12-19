#!/bin/bash
# tools-local/onnode.sh -c 4 -t 0:15:00 -m 16G -- wt/ne2-exp/implementation/ne2/dbg.sh <label> <row file>...
set -u
R=$(cd "$(dirname "$0")/../../../.." && pwd)
D=$(cd "$(dirname "$0")" && pwd)
label=$1; shift
export JULIA_DEPOT_PATH=$R/wt/ne2-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
ulimit -c 0; ulimit -v 16000000
cd "$D"
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), TraitWorld $(git -C $R/wt/ne2-tw rev-parse --short HEAD)$(git -C $R/wt/ne2-tw diff --quiet || echo '+dirty')"
  for f in "$@"; do echo "=== $f"; timeout -s QUIT 300 nice -n 10 $R/julia-next/julia --startup-file=no --project=$R/wt/ne2-tw dbg.jl "$f"; done; } > "$D/logs/dbg-$label.log" 2>&1
echo "exit $?"
