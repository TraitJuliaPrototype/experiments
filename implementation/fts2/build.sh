#!/bin/bash
# FT-S2: build wt/fts2-julia on a compute node.   tools-local/onnode.sh -c 32 -t 1:00:00 -- bash <this> <label>
R=$(cd "$(dirname "$0")/../../../../.." && pwd); ulimit -c 0
L=$R/wt/fts2-root/experiments/implementation/fts2/logs/build-$1.out
bash $R/tools-local/build.sh wt/fts2-julia > $L 2>&1
tail -3 $R/wt/fts2-julia/tw-build.log >> $L
grep -q "BUILD EXIT 0" $R/wt/fts2-julia/tw-build.log && echo "BUILD OK" || echo "BUILD FAILED"
