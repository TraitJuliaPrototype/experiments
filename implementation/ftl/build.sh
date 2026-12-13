#!/bin/bash
# FT-L: build a julia tree on a compute node (default wt/ftl-julia).
#     tools-local/onnode.sh -c 32 -t 1:30:00 -- bash <this> <label> [tree]
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound; ulimit -c 0
T=${2:-wt/ftl-julia}
L=$H/logs/build-$1.out
echo "# build $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) tree $T git $(git -C $W/$T rev-parse --short=10 HEAD)$(git -C $W/$T diff --quiet || echo +dirty)" > $L
bash $W/tools-local/build.sh $T >> $L 2>&1
tail -3 $W/$T/tw-build.log >> $L
grep -q "BUILD EXIT 0" $W/$T/tw-build.log && echo "BUILD OK $1" | tee -a $L || echo "BUILD FAILED $1" | tee -a $L
