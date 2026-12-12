#!/bin/bash
# FT-S3: build wt/fts3-julia on a compute node.   tools-local/onnode.sh -c 32 -t 1:30:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); W=$(cd "$H/../../../../.." && pwd); ulimit -c 0
L=$H/logs/build-$1.out
bash $W/tools-local/build.sh wt/fts3-julia > $L 2>&1
tail -3 $W/wt/fts3-julia/tw-build.log >> $L
grep -q "BUILD EXIT 0" $W/wt/fts3-julia/tw-build.log && echo "BUILD OK" || echo "BUILD FAILED"
