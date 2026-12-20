#!/bin/bash
# The review's probes on the ne3 builds: julia wt/ne3-julia (f5889f50ce), TraitWorld wt/ne3-tw (ne3 a141563), a depot of
# the review's own first (wt/ne-review-depot), the stage's depot read after it.
#     tools-local/onnode.sh -c 4 -t 0:30:00 -m 16G -- bash wt/ne-review-exp/implementation/ne-review/run.sh <label> [ids...]
set -u
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1
label=$1; shift
mkdir -p $R/wt/ne-review-depot
export JULIA_DEPOT_PATH=$R/wt/ne-review-depot:$R/wt/ne3-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
ulimit -c 0; ulimit -v 16000000
J="$R/wt/ne3-julia/julia --startup-file=no"
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $R/wt/ne3-julia rev-parse --short HEAD), TraitWorld $(git -C $R/wt/ne3-tw rev-parse --short HEAD)$(git -C $R/wt/ne3-tw diff --quiet || echo '+dirty')"
  timeout 1500 nice -n 10 $J --project=$R/wt/ne3-tw $H/probes.jl "$@"
  echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } 2>&1 | tee "$H/logs/probes-$label.log"
