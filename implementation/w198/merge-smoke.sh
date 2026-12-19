#!/bin/bash
# W-197 and W-198 (the hooks in a build; Base's declared sets) merged: julia-next built at the merged head, then the smoke run on the merged heads (julia-next,
# TraitWorld, experiments main, the workspace's depot): the corpus and the gates n108 to n126, n9, n74, n83 to n85, n95, n101 (the
# design's comparison set), and n75, which fails as on `next` before the merge (open issue 289). No `src/*.c` changed, so no
# static check of GC roots.
#     tools-local/onnode.sh -c 32 -t 2:30:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; ulimit -c 0
cd "$R"; source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
J=$R/julia-next/julia; L=$H/logs/merge-smoke-$label.log
echo "# merge-smoke $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia-next $(git -C $R/julia-next log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) experiments $(git -C $R/experiments log -1 --format=%h)" > $L
echo "## build" >> $L
bash "$R/tools-local/build.sh" julia-next >> $L 2>&1
tail -1 "$R/julia-next/tw-build.log" >> $L
grep -q "BUILD EXIT 0" "$R/julia-next/tw-build.log" || { echo "BUILD FAILED" >> $L; exit 1; }
echo "## corpus" >> $L
nice -n 10 $J --startup-file=no --project=$R/TraitWorld $R/experiments/implementation/must-refuse/run.jl -v >> $L 2>&1
for g in 'n108_*' 'n109_*' 'n110_*' 'n111_*' 'n112_*' 'n113_*' 'n114_*' 'n115_*' 'n116_*' 'n117_*' 'n118_*' 'n119_*' 'n120_*' 'n121_*' 'n122_*' 'n123_*' 'n124_*' 'n125_*' 'n126_*' 'n9_*' 'n74_*' 'n83_*' 'n84_*' 'n85_*' 'n95_*' 'n101_*' 'n75_*'; do
  TW_ROOT=$R LIB=$R/TraitWorld bash $R/experiments/implementation/gates/run_all.sh $R/julia-next "$g" >> $L 2>&1
done
grep -E "^(#|rows:|PASS|FAIL|gates:|BUILD)" $L
