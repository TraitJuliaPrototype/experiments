#!/bin/bash
# FT-T1: build wt/ftt1-julia on a compute node.   tools-local/onnode.sh -c 32 -t 1:30:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound; ulimit -c 0
L=$H/logs/build-$1.out
bash $W/tools-local/build.sh wt/ftt1-julia > $L 2>&1
tail -3 $W/wt/ftt1-julia/tw-build.log >> $L
grep -q "BUILD EXIT 0" $W/wt/ftt1-julia/tw-build.log && echo "BUILD OK" || echo "BUILD FAILED"
