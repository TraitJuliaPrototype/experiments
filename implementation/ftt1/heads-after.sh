#!/bin/bash
# After FT-T1's merge: build julia-next at the merged head, then the smoke gates on the merged heads (julia-next, TraitWorld).
#     tools-local/onnode.sh -c 32 -t 1:30:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); ulimit -c 0
bash $R/tools-local/build.sh julia-next > $H/logs/build-heads-after.out 2>&1
grep -q "BUILD EXIT 0" $R/julia-next/tw-build.log || { echo "BUILD FAILED"; exit 1; }
source "$R/env.sh" > /dev/null 2>&1
L=$H/logs/gates-heads-after.log
echo "# $(date -Is) $(hostname) julia-next $(git -C $R/julia-next log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h)" > $L
for g in 'n102_*' 'n103_*' 'n36_*' 'n101_*' 'n86_*'; do
  TW_ROOT=$R LIB=$R/TraitWorld bash $R/experiments/implementation/gates/run_all.sh $R/julia-next "$g" 2>&1 | grep -E "^(PASS|FAIL|gates:)" >> $L
done
cat $L
