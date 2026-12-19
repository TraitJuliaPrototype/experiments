#!/bin/bash
# E-649: open issue 318's hang located and fixed. (1) which of isempty's methods Julia's inference does not end on,
# (2) SolverOptions's entry alone, (3) ODECore's every entry, each under a time limit (SIGQUIT prints where it is).
#     tools-local/onnode.sh -c 4 -t 0:45:00 -m 24G -- wt/ne2-exp/implementation/ne2/hang2.sh <label>
set -u
R=$(cd "$(dirname "$0")/../../../.." && pwd)
D=$(cd "$(dirname "$0")" && pwd)
label=$1
export JULIA_DEPOT_PATH=$R/wt/ne2-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true FTA2_PROGRESS=1
ulimit -c 0; ulimit -v 24000000
J="nice -n 10 $R/julia-next/julia --startup-file=no --threads=1,1 --project=$D/env"
cd "$D"
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), TraitWorld $(git -C $R/wt/ne2-tw rev-parse --short HEAD)$(git -C $R/wt/ne2-tw diff --quiet || echo '+dirty')"
  echo "=== (1) isempty's methods"; timeout -s QUIT 200 $J isempty_methods.jl 2>&1 | grep -v '^\(jl_\|unknown function\|.*subtype\.c\|.*jltypes\.c\)' | head -120
  echo "=== (2) SolverOptions"; FTA2_TRACE=0 timeout -s QUIT 400 $J hang.jl 3000 SolverOptions 5
  echo "=== (3) every entry"; FTA2_TRACE=0 timeout -s QUIT 1500 $J hang.jl 3000 SolverOptions 5 all
} > "$D/logs/hang-$label.log" 2>&1
echo "exit $?"
