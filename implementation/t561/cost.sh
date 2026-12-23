#!/bin/bash
# t561 (E-933): what the stage costs, on a tree.    TREE=wt/<tree> cost.sh <label>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true JULIA_NUM_THREADS=1
JT=$R/$TREE; export JULIA_DEPOT_PATH=$R/wt/t561-depot/$(basename $JT):$R/.julia-depot:; mkdir -p $R/wt/t561-depot/$(basename $JT); o=$H/logs/cost-$1.log; D=$R/wt/t561-depot/cost-$1; mkdir -p $D
echo "node $(hostname -s), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short HEAD)$(git -C $JT diff --quiet || echo '+dirty'), the checkouts of the packages" > $o
for p in ${PKGS:-TraitDifferentialEquations TraitMakie TraitTables Base}; do
  P=$R/$p; [ $p = Base ] && P=$R/wt/t527-tw
  [ -d $P ] || { echo "$p: no checkout" >> $o; continue; }
  j="$JT/julia -t1 --startup-file=no --project=$P"
  $j $H/infer.jl $p 0 > $D/o 2>&1 || { echo "$p FAILED: $(grep -m1 ERROR $D/o | cut -c1-200)" >> $o; continue; }
  $j $H/infer.jl $p types $D/types-$p >> $o 2>&1
  if [ $p != Base ]; then perf stat -r 3 -x, -e instructions:u -o $D/u $j -e "using $p" > /dev/null 2>&1; echo "  using it: $(awk -F, '/instr/ {printf "%.3f G instructions (+- %s)", $1/1e9, $4}' $D/u)" >> $o; fi
  for r in 0 1; do perf stat -r 3 -x, -e instructions:u -o $D/p$r $j $H/infer.jl $p $r > $D/o$r 2>&1; done
  echo "  $(tail -1 $D/o1): $(cat $D/p1 $D/p0 | awk -F, '/instr/ {if (!a) {a=$1; e=$4} else printf "%.3f G instructions (+- %s of the process)", (a-$1)/1e9, e}')" >> $o
done
stat -c '%n %s' $JT/usr/lib/julia/sys.so $JT/usr/lib/julia/sysfacts.so >> $o; cat $o
