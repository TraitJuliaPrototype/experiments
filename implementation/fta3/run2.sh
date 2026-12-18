#!/bin/bash
# E-597 (W-192 FT-A3, the design revised after its review): probe2.jl's cases on a compute node, one thread each.
#     tools-local/onnode.sh -c 4 -m 48G -t 0:59:00 -- bash <this> <tag> [cprows allrows tablecore odecore session session2 …]
# Each case writes logs/probe2-<case>-<tag>.log and starts afresh: a preempted job is run again with the same tag.
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
tag=$1; shift
cases=${@:-cprows allrows tablecore session session2 odecore}
J=${J_FTA3:-$W/wt/fta3-julia/julia}
export JULIA_DEPOT_PATH=$W/wt/fta3-depot:$W/.julia-depot:
for c in $cases; do
  case $c in
    allrows) args="rows $(cat $H/../fta3-review/logs/all-row-ids.txt)"; env=$H/env ;;
    odecore) args=odecore; env=$H/env-odecore ;;
    *) args=$c; env=$H/env ;;
  esac
  nice -n 10 $J -t1 --startup-file=no --project=$env $H/probe2.jl $args > $H/logs/probe2-$c-$tag.log 2>&1
  echo "$c: exit $? $(tail -1 $H/logs/probe2-$c-$tag.log)"
done
