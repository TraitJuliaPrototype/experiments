#!/bin/bash
# The Opus review of FT-A3's design (2026-12-18): E-596's probe again, with the review's additions (probe.jl, marked
# "(review)"), on a compute node, one thread each, in the review's own depot first.
#     tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> <tag> [rows|box|tablecore|session|session2|cprows …]
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
tag=$1; shift
[ -n "${FTA3_CONSTFRAME:-}" ] && export FTA3_CONSTFRAME
cases=${@:-rows box tablecore session session2 cprows}
J=${J_FTA3:-$W/wt/fta3-julia/julia}
export JULIA_DEPOT_PATH=$W/wt/fta3-review-depot:$W/wt/fta3-depot:$W/.julia-depot:
for c in $cases; do
  nice -n 10 $J -t1 --startup-file=no --project=$H/env $H/probe.jl $c > $H/logs/probe-$c-$tag.log 2>&1
  echo "$c: exit $? $(tail -1 $H/logs/probe-$c-$tag.log)"
done
