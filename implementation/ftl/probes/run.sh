#!/bin/bash
# FT-L's probes P1 and P3 on a julia tree (default wt/ftl-julia).
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label> [julia tree]
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound; P=$(cd "$H/../.." && pwd)
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
T=${2:-wt/ftl-julia}; J=$W/$T/julia
export JULIA_DEPOT_PATH=$W/wt/ftl-depot-probes-$1:$W/.julia-depot:
L=$H/../logs/probes-$1.txt
echo "# probes $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) julia $T $(git -C $W/$T rev-parse --short=10 HEAD)$(git -C $W/$T diff --quiet || echo +dirty)" > $L
run() { nice -n 10 $J --startup-file=no --project=$P "$@" >> $L 2>&1; }
nice -n 10 $J --startup-file=no --project=$P -e 'push!(LOAD_PATH, joinpath(ARGS[1], "pkgs")); using GD, GP1, GP3, GP4, GP5' $H > $H/../logs/probes-precompile-$1.txt 2>&1
JULIA_MEMBERSHIP_LOG=1 nice -n 10 $J --startup-file=no --project=$P -e 'push!(LOAD_PATH, joinpath(ARGS[1], "pkgs")); using GP1, GP3, GP4, GP5' $H 2> $H/../logs/probes-walk-$1.txt
for m in image session; do run $H/p1.jl $m; done
run $H/p3.jl image
for m in image session; do run $H/p4.jl $m; done
[ -n "${CUTCTL:-}" ] && FTL_CUT=0 run $H/p4.jl image
for m in image session; do run $H/p5.jl $m; done
GP3_ORDER=member-first run $H/p3.jl session
GP3_ORDER=patterns-first run $H/p3.jl session
echo "# after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
grep -E "^(P1|P3|P4|P5|#)" $L
