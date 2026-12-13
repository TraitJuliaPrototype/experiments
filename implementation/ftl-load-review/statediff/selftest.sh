#!/bin/bash
# statediff's check on itself: R8's and R9's packages, where the cut leaves a fast path set (g8(::RX8), vb9).
#     tools-local/onnode.sh -c 4 -t 0:15:00 -- bash <this> <label> [julia tree]
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound; P=$(cd "$H/../.." && pwd)
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
T=${2:-wt/ftl-load-julia}; J=$W/$T/julia
export JULIA_DEPOT_PATH=$W/wt/ftl-load-review-depot-r8b:$W/.julia-depot:
export JULIA_LOAD_PATH="@:$H/../pkgs:@stdlib"
O=$H/../logs/statediff-$1; mkdir -p $O; L=$H/../logs/statediff-$1.txt
echo "# statediff self-test $1 $(date -Is) $(hostname) julia $T $(git -C $W/$T rev-parse --short=10 HEAD)" > $L
for c in 0 15; do FTL_CUT=$c nice -n 10 $J --startup-file=no --project=$P $H/dump.jl $O/probe-$c.txt RD RA8 RA9 >> $L 2>&1; done
nice $J --startup-file=no $H/compare.jl $O/probe-0.txt $O/probe-15.txt list >> $L 2>&1
cat $L
