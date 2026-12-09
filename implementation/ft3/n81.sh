#!/bin/bash
# FT-3's gate on the FT-3 trees, on a compute node: bash experiments/implementation/ft3/n81.sh <label>
R=$(cd "$(dirname "$0")/../../.." && pwd)
LIB=wt/ft3-tw "$R/tools-local/onnode.sh" -c 4 -t 0:40:00 -- experiments/implementation/gates/run_all.sh wt/ft3-julia 'n81_*' > "$R/experiments/implementation/ft3/logs/n81-$1.log" 2>&1
tail -40 "$R/experiments/implementation/ft3/logs/n81-$1.log"
