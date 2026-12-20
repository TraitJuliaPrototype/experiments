#!/bin/bash
# E-659: worlds.jl in fresh processes, three runs per arm, interleaved: julia ne3 without the library, with the library
# (TraitWorld ne3) calling native inference from the latest world and from the compiler's world; julia next with
# TraitWorld unified (no engine) from the latest world, a control.
#     tools-local/onnode.sh -c 4 -t 0:20:00 -m 16G -- bash wt/ne-review-exp/implementation/ne-review/worlds.sh <label>
set -u
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1
label=$1
ulimit -c 0; ulimit -v 16000000
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia ne3 $(git -C $R/wt/ne3-julia rev-parse --short HEAD), next $(git -C $R/julia-next rev-parse --short HEAD), TraitWorld ne3 $(git -C $R/wt/ne3-tw rev-parse --short HEAD), unified $(git -C $R/TraitWorld rev-parse --short HEAD)$(git -C $R/TraitWorld diff --quiet || echo '+dirty')"
  for run in 1 2 3; do
    JULIA_DEPOT_PATH=$R/wt/ne-review-depot:$R/wt/ne3-depot:$R/.julia-depot: nice -n 10 $R/wt/ne3-julia/julia --startup-file=no $H/worlds.jl nolib latest
    JULIA_DEPOT_PATH=$R/wt/ne-review-depot:$R/wt/ne3-depot:$R/.julia-depot: nice -n 10 $R/wt/ne3-julia/julia --startup-file=no --project=$R/wt/ne3-tw $H/worlds.jl lib latest
    JULIA_DEPOT_PATH=$R/wt/ne-review-depot:$R/wt/ne3-depot:$R/.julia-depot: nice -n 10 $R/wt/ne3-julia/julia --startup-file=no --project=$R/wt/ne3-tw $H/worlds.jl lib typeinf
    JULIA_DEPOT_PATH=$R/wt/ne-review-depot-next:$R/wt/ne3-depot-heads:$R/.julia-depot: nice -n 10 $R/julia-next/julia --startup-file=no --project=$R/TraitWorld $H/worlds.jl lib latest
  done
  echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } 2>&1 | tee "$H/logs/worlds-$label.log"
