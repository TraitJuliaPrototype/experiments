#!/bin/bash
# m424 (E-794): cost.jl on the two trees, alternating in one job on one node.   cost.sh <rounds>
H=$(cd "$(dirname "$0")" && pwd); W=$(cd $H/../../.. && pwd)
for r in $(seq 0 ${1:-6}); do for t in w352c-julia m424-julia; do
  JT=$W/$t; ( source $H/common.sh; [ $r = 0 ] && { [ $t = w352c-julia ] && header > $H/logs/cost.log || header >> $H/logs/cost.log; $J -e 'using TraitWorld' > /dev/null 2>&1; } || echo "$t: $($J $H/cost.jl 2>&1)" >> $H/logs/cost.log )
done; done; cat $H/logs/cost.log
