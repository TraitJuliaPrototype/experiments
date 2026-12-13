#!/bin/bash
# The review's probes (writeup/reviews/2026-12-13-gt42-rule.md), on julia-next (the rule in force).
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=/p/projects/coen/julia-trait-bound
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
J=${JN:-$W/julia-next/julia}   # env.sh exports J (vanilla); JN overrides
export JULIA_DEPOT_PATH=$W/wt/gt42-depot-$1:$W/.julia-depot:
L=$H/logs/probes-$1.txt
echo "# probes $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) julia $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)')" > $L
run() { nice -n 10 $J --startup-file=no --project=$H/.. "$@" >> $L 2>&1; }
# precompile the images first (each package once)
nice -n 10 $J --startup-file=no --project=$H/.. -e 'push!(LOAD_PATH, joinpath(ARGS[1], "pkgs")); using GD, GP1, GQ, GP2, GR2, GP3' $H > $H/logs/precompile-$1.txt 2>&1
JULIA_MEMBERSHIP_LOG=1 nice -n 10 $J --startup-file=no --project=$H/.. -e 'push!(LOAD_PATH, joinpath(ARGS[1], "pkgs")); using GP1, GP2, GP3' $H 2> $H/logs/walk-$1.txt
for m in image session; do run $H/p1.jl $m; run $H/p1b.jl $m; done
for o in QPR PQR PRQ; do run $H/p2.jl $o; done
run $H/p3.jl image
GP3_ORDER=member-first run $H/p3.jl session
GP3_ORDER=patterns-first run $H/p3.jl session
echo "# after load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
