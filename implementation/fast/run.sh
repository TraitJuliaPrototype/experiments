#!/bin/bash
# run.sh: fast.jl in the trees of stage quick (TraitWorld a36cf95, julia 38e69505a4), then each binary five times, alone on its cores
R=/p/projects/coen/julia-trait-bound; H=$(cd "$(dirname "$0")" && pwd); O=$R/wt/fast-tmp; mkdir -p $O; hostname; date -Is; cat /proc/loadavg
rm -rf $O/quick* $O/small*; $R/experiments/implementation/quick2/j.sh $H/fast.jl $O 2>&1
cd $R/wt/quick-root/work; ls -laL $O | tail -n +2
for i in 1 2 3 4 5; do for b in quick small small-fast; do [ -e $O/$b ] && { echo "--- $b"; ( TIMEFORMAT='whole %R s'; time $O/$b visit1.csv 20000 ) 2>&1; }; done; done
