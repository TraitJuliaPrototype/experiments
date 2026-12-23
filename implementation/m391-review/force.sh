#!/bin/bash
# m391-review (E-871): prog/force.jl over builds.   [BUILDS="next fix" K=4] force.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; head_ force >> $log
for b in ${BUILDS:-next fix}; do warm $b; S=$R/wt/m391r-depot/st-$b.so; gcc -O1 -shared -fPIC -I $(tree $b)/usr/include/julia -o $S $H/prog/state.c; echo "# $b: $(rev_ $b)" >> $log; for m in ${M:-once six}; do for k in $(seq ${K:-4}); do
  o=$(env $(envof $b) HN=6000 RV_SO=$S timeout -s KILL 100 $(tree $b)/julia -t 2,1 --startup-file=no $H/prog/force.jl $m ${X:-} 2>&1); rc=$?
  echo "$b $k $m ${X:-}: exit $rc $(echo "$o" | grep -aE '^force|rror|signal \(' | head -3 | cut -c1-300 | tr '\n' ' ')" | tee -a $log; done; done; done
