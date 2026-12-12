#!/bin/bash
# The review of FT-S2 (writeup/reviews/2026-12-12-fts2.md): probes and corpus rows on the stage's trees and the heads.
#     tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> <tag> <fts2|heads> <probes [groups…] | rows [ids…]>
R=/p/projects/coen/julia-trait-bound; tag=$1; st=$2; what=$3; shift 3; ulimit -c 0
source $R/env.sh > /dev/null 2>&1
H=$R/wt/fts2-review-exp/implementation/fts2-review; mkdir -p $H/logs
case $st in
  fts2)  J=$R/wt/fts2-julia/julia; LIB=$R/wt/fts2-tw;  D=$R/wt/fts2-depot ;;
  heads) J=$R/julia-next/julia;    LIB=$R/TraitWorld;  D=$R/wt/fts2-depot-heads ;;
esac
export JULIA_DEPOT_PATH=$D:$R/.julia-depot:
L=$H/logs/$what-$st-$tag.log
echo "# $what $st $tag $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $(dirname $J) log -1 --format=%h) TraitWorld $(git -C $LIB log -1 --format=%h)" > $L
if [ $what = probes ]; then
  for g in "$@"; do
    echo "################ $g" >> $L
    timeout 900 nice -n 10 $J --startup-file=no --project=$LIB $H/probes.jl $g >> $L 2>&1; echo "exit $?" >> $L
  done
else
  timeout 1800 nice -n 10 $J --startup-file=no --project=$LIB $R/wt/fts2-review-exp/implementation/must-refuse/run.jl -v "$@" >> $L 2>&1
fi
cat $L
