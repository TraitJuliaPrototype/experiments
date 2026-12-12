#!/bin/bash
# E-581 (FT-S3): the image with and without the check, inspected. ODECore and TableCore on the heads.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -- bash experiments/implementation/fts3/image.sh <tag> [heads|fts3]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
tag=$1; st=${2:-heads}
case $st in heads) J=$W/julia-next/julia ;; fts3) J=$W/wt/fts3-julia/julia ;; esac
for l in odecore:ODECore:ODECore tables:TraitTables:TableCore; do
  IFS=: read lab pkg mod <<< "$l"
  JULIA_DEPOT_PATH=$W/wt/fts3-depot-img-$st:$W/.julia-depot: nice -n 10 $J --startup-file=no --project=$H/env-$lab-$st $H/image.jl $pkg $mod $lab-$st $W/wt/fts3-images \
    > $H/logs/image-$lab-$st-$tag.txt 2>&1
  echo "$lab $st exit $?"
done
