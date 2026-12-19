#!/bin/bash
# m305 review (E-629): gate n122 (../gates/n122_member_queue_ends.jl, as on the stage's branch) on the fix, with the
# review's depot.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:20:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
T=$R/wt/m305-julia; export JULIA_DEPOT_PATH=$R/wt/m305-review-depot/m305-julia:$R/.julia-depot:
L=$H/logs/gate-n122-fix.log
echo "# n122 on julia wt/m305-julia ($($T/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)')) $(date -Is) $(hostname)" > $L
nice -n 10 $T/julia --startup-file=no --project=$R/TraitWorld $H/../gates/n122_member_queue_ends.jl >> $L 2>&1; echo "exit $?" >> $L
cat $L
