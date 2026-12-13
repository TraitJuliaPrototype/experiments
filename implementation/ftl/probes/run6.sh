#!/bin/bash
# FT-L: P6 on a julia tree under the cut's masks (ftl-load), and as a session.
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label> [tree] [masks]
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound; P=$(cd "$H/../.." && pwd)
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
T=${2:-wt/ftl-load-julia}; J=$W/$T/julia
export JULIA_DEPOT_PATH=$W/wt/ftl-depot-probes6-$1:$W/.julia-depot:
L=$H/../logs/probes6-$1.txt
echo "# P6 $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) julia $T $(git -C $W/$T rev-parse --short=10 HEAD)" > $L
nice -n 10 $J --startup-file=no --project=$P -e 'push!(LOAD_PATH, joinpath(ARGS[1], "pkgs")); using GD, GP6' $H > /dev/null 2>&1
for c in ${3:-15 0 5 13 7}; do FTL_CUT=$c nice -n 10 $J --startup-file=no --project=$P $H/p6.jl image >> $L 2>&1; done
nice -n 10 $J --startup-file=no --project=$P $H/p6.jl session >> $L 2>&1
cat $L
