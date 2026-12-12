#!/bin/bash
# FT-S3: forms.jl for TableCore and ODECore on the stage's trees. tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
  IFS=: read lab pkg mod <<< "$l"
  E=$H/env-$lab-fts3; mkdir -p $E; cp $H/env-$lab-heads/Project.toml $E/
  sed "s|\"$W/TraitWorld\"|\"$W/wt/fts3-tw\"|" $H/env-$lab-heads/Manifest.toml > $E/Manifest.toml
  JULIA_DEPOT_PATH=$W/wt/fts3-depot-fts3:$W/.julia-depot: nice -n 10 $W/wt/fts3-julia/julia --startup-file=no --project=$E $H/forms.jl $pkg $mod > $H/logs/forms-$lab-$1.txt 2>&1
  echo "$lab exit $?"
done
