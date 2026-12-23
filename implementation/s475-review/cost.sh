#!/bin/bash
# the stage's cost.jl on the stage and on the review's head, two runs each; user instructions, 10^9.   cost.sh <build>...   Log: logs/cost.log
source "$(dirname "$0")/env.sh"; L=$H/logs/cost.log; echo "# ../s475/prog/cost.jl, 10^9 user instructions, two runs" > $L
for b in "$@"; do (use $b; echo "# $(head_ $b)" >> $L; $J --startup-file=no -e 'using TraitWorld' >/dev/null 2>&1); done
for c in "insert 0" "insert 300" "insert 900" "plain 0" "plain 2000" "match 0" "match 500"; do for b in "$@"; do use $b; o=
  for k in 1 2; do perf stat -x, -e instructions:u -o $DEP/ps.txt $J --startup-file=no $H/../s475/prog/cost.jl $c > $DEP/out/cost.txt 2>&1 || tail -2 $DEP/out/cost.txt >> $L; o="$o $(grep instr $DEP/ps.txt | awk -F, '{printf "%.2f", $1/1e9}')"; done
  echo "$c $b:$o" >> $L; done; done
