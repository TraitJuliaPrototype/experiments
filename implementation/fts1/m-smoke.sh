#!/bin/bash
# FT-S1 merged: a smoke check on the merged heads (julia-next, TraitWorld; the gates of experiments main).
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash experiments/implementation/fts1/m-smoke.sh <label>
R=$(cd "$(dirname "$0")/../../.." && pwd); label=$1
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
J=$R/julia-next/julia; H=$R/experiments/implementation/fts1; L=$H/logs/merged-$label.log
echo "# merged $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia-next $(git -C $R/julia-next log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) experiments $(git -C $R/experiments log -1 --format=%h)" > $L
echo "## corpus" >> $L
nice -n 10 $J --startup-file=no --project=$R/TraitWorld $R/experiments/implementation/must-refuse/run.jl >> $L 2>&1
echo "## gates n97 n83 n36" >> $L
for p in n97 n83 n36; do LIB=TraitWorld bash $R/experiments/implementation/gates/run_all.sh julia-next "$p*" >> $L 2>&1; done
echo "## libeach" >> $L
nice -n 10 $J --startup-file=no --project=$R/TraitWorld $R/experiments/implementation/ft3/libtests.jl $R/TraitWorld >> $L 2>&1
grep -E "^(rows:|PASS n|FAIL|files:)" $L
