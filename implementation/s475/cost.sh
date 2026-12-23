#!/bin/bash
# E-891: cost.jl on the control and the stage's build, two runs each; user instructions, 10^9.
#     tools-local/onnode.sh -c 2 -m 12G -t 0:30:00 -- bash <this>
source "$(dirname "$0")/env.sh"; L=$H/logs/cost.log; echo "# cost | $(head_ base) | $(head_ fix) | load $(cut -d' ' -f1-3 /proc/loadavg)" > $L
for b in base fix; do (use $b; $J --startup-file=no -e 'using TraitWorld'); done
for c in "insert 0" "insert 300" "insert 900" "plain 0" "plain 2000" "match 0" "match 500"; do for b in base fix; do use $b; o=
  for k in 1 2; do perf stat -x, -e instructions:u -o $DEP/ps.txt $J --startup-file=no $H/prog/cost.jl $c > $DEP/out/cost.txt 2>&1 || cat $DEP/out/cost.txt >> $L; o="$o $(grep instr $DEP/ps.txt | awk -F, '{printf "%.2f", $1/1e9}')"; done
  echo "$c $b:$o" >> $L; done; done; cat $L
