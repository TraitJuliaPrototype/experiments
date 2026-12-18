#!/bin/bash
# E-596 (W-192 FT-A3): the probe's cases on a compute node, one thread each, in a depot of its own.
#     tools-local/onnode.sh -c 4 -t 0:45:00 -- bash <this> <tag> [rows|box|tablecore …]
# Each case writes logs/probe-<case>-<tag>.log; a preempted job is run again with the same tag (each case starts afresh).
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
tag=$1; shift
[ -n "${FTA3_CONSTFRAME:-}" ] && export FTA3_CONSTFRAME
cases=${@:-rows box tablecore}
J=${J_FTA3:-$W/wt/fta3-julia/julia}
export JULIA_DEPOT_PATH=$W/wt/fta3-depot:$W/.julia-depot:
for c in $cases; do
  nice -n 10 $J -t1 --startup-file=no --project=$H/env $H/probe.jl $c > $H/logs/probe-$c-$tag.log 2>&1
  echo "$c: exit $? $(tail -1 $H/logs/probe-$c-$tag.log)"
done
