#!/bin/bash
# E-581: inspect the images image.sh saved (wt/fts3-images/<label>-<with|without>/), no precompile.
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash experiments/implementation/fts3/inspect.sh <tag> [heads|fts3]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
tag=$1; st=${2:-heads}
case $st in heads) J=$W/julia-next/julia ;; fts3) J=$W/wt/fts3-julia/julia ;; esac
for l in odecore:ODECore tables:TraitTables; do
  IFS=: read lab pkg <<< "$l"
  for w in without with; do
    D=$W/wt/fts3-images/$lab-$st-$w; ji=$(ls $D/*.ji); so=$(ls $D/*.so)
    echo "### $lab $st $w" >> $H/logs/inspect-$st-$tag.txt
    JULIA_DEPOT_PATH=$W/wt/fts3-depot-img-$st:$W/.julia-depot: nice -n 10 $J --startup-file=no --project=$H/env-$lab-$st $H/inspect.jl $ji $so $pkg >> $H/logs/inspect-$st-$tag.txt 2>&1
  done
done
