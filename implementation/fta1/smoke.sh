#!/bin/bash
# FT-A1: the smoke run on the merged heads (julia-next, TraitWorld, experiments main, the workspace's depot): the corpus
# and the gates n105 to n107, n76, n25, n56, n72; Julia's static check of GC roots over the C files the stage changed.
#     tools-local/onnode.sh -c 8 -t 1:30:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
J=$R/julia-next/julia; L=$H/logs/smoke-$label.log
echo "# smoke $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia-next $(git -C $R/julia-next log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) experiments $(git -C $R/experiments log -1 --format=%h)" > $L
echo "## corpus" >> $L
nice -n 10 $J --startup-file=no --project=$R/TraitWorld $R/experiments/implementation/must-refuse/run.jl -v >> $L 2>&1
for g in 'n105_*' 'n106_*' 'n107_*' 'n76_*' 'n25_*' 'n56_*' 'n72_*'; do
  TW_ROOT=$R LIB=$R/TraitWorld bash $R/experiments/implementation/gates/run_all.sh $R/julia-next "$g" >> $L 2>&1
done
echo "## sagc" >> $L
bash $R/experiments/implementation/w163/sagc.sh $R/julia-next $R/julia-next $H/logs/sagc-$label.log gf.c datatype.c subtype.c staticdata.c gc-stock.c >> $L 2>&1
tail -2 $H/logs/sagc-$label.log >> $L
grep -E "^(#|rows:|PASS|FAIL|gates:|checked:)" $L
