#!/bin/bash
# FT-T2 (E-590): forms.jl for TableCore and ODECore: the heads, the stage with the port unchanged (ftt2), the stage with the
# port following the design (ftt2p, wt/ftt2-tde).    tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
for st in ${SETTINGS:-heads ftt2 ftt2p}; do
  case $st in heads) J=$W/julia-next/julia; DEP=$W/wt/ftt2-depot-heads ;; ftt2) J=$W/wt/ftt2-julia/julia; DEP=$W/wt/ftt2-depot-ftt2 ;; ftt2p) J=$W/wt/ftt2-julia/julia; DEP=$W/wt/ftt2-depot-ftt2p ;; esac
  for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
    IFS=: read lab pkg mod <<< "$l"
    [ -d $H/env-$lab-$st ] || continue
    JULIA_DEPOT_PATH=$DEP:$W/.julia-depot: nice -n 10 $J --startup-file=no --project=$H/env-$lab-$st $H/forms.jl $pkg $mod > $H/logs/forms-$lab-$st-$1.txt 2>&1
    echo "$lab $st exit $?: $(grep '^uses outside' $H/logs/forms-$lab-$st-$1.txt)"
  done
done
