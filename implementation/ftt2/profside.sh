#!/bin/bash
# FT-T2 after the review (E-591): profside.jl on the heads and the stage, one after another in one job on one node, each
# with its depot of measure.sh (images written).    tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> <tag> [lab]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
tag=$1; lab=${2:-odecore}
case $lab in tables) pkg=TraitTables; mod=TableCore ;; odecore) pkg=ODECore; mod=ODECore ;; esac
L=$H/logs/profside-$lab-$tag.log; echo "# profside $tag $lab $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)" > $L
for st in heads ftt2; do
  case $st in heads) J=$W/julia-next/julia; DEP=$W/wt/ftt2-depot-mheads ;; ftt2) J=$W/wt/ftt2-julia/julia; DEP=$W/wt/ftt2-depot-mftt2 ;; esac
  JULIA_DEPOT_PATH=$DEP:$W/.julia-depot: nice -n 10 $J --startup-file=no --project=$H/env-$lab-$st $H/profside.jl $pkg $mod $lab-$st-$tag >> $L 2>&1
  echo "exit $?" >> $L
done
echo "# load after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
