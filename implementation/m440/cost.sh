#!/bin/bash
# m440 (E-859): cost.jl and the library's load on `next` and the fix, alternating in one job on one node.   cost.sh <rounds>
H0=$(cd "$(dirname "$0")" && pwd); W=$(cd $H0/../../.. && pwd); o=$H0/logs/cost.log; : > $o
for r in $(seq 0 ${1:-5}); do for t in m424-julia m440-julia; do
  JT=$W/$t; ( source $H0/common.sh; if [ $r = 0 ]; then header >> $o; s=$(date +%s.%N); $J -e 'using TraitWorld' > /dev/null 2>&1; echo "$t: first load with precompile $(echo "$(date +%s.%N) - $s" | bc) s" >> $o
    else echo "$t: $($J $H/cost.jl 2>&1); load $($J -e 't = time_ns(); using TraitWorld; print(round((time_ns() - t) / 1e9; digits = 3))' 2>&1) s" >> $o; fi )
done; done; cat $o
