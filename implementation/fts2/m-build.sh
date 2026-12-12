#!/bin/bash
# FT-S2 merged: build julia-next at the merged head, then the smoke check on the merged heads (julia-next, TraitWorld):
# the corpus, gates n82, n86, n99, n100, n36, the library's files.
#     tools-local/onnode.sh -c 32 -t 2:00:00 -- bash <this> <label>
R=$(cd "$(dirname "$0")/../../../../.." && pwd); label=$1; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1
H=$R/wt/fts2-root/experiments/implementation/fts2; L=$H/logs/merged-$label.log
bash $R/tools-local/build.sh julia-next > $H/logs/build-m-$label.out 2>&1
tail -2 $R/julia-next/tw-build.log >> $H/logs/build-m-$label.out
echo "# merged $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia-next $(git -C $R/julia-next log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h)" > $L
grep -q "BUILD EXIT 0" $R/julia-next/tw-build.log || { echo "BUILD FAILED" >> $L; exit 1; }
J=$R/julia-next/julia
echo "## corpus" >> $L
nice -n 10 $J --startup-file=no --project=$R/TraitWorld $H/../must-refuse/run.jl >> $L 2>&1
for p in n82 n86 n99 n100 n36; do TW_ROOT=$R/wt/fts2-root LIB=$R/TraitWorld bash $H/../gates/run_all.sh $R/julia-next "$p*" >> $L 2>&1; done
echo "## libeach" >> $L
nice -n 10 $J --startup-file=no --project=$R/TraitWorld $H/../ft3/libtests.jl $R/TraitWorld >> $L 2>&1
grep -E "^(rows:|PASS n|FAIL|files:)" $L
