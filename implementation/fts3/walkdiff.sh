#!/bin/bash
# FT-S3: ODECore's profile in both settings with the walk's instances dumped by method (walkdump), for a diff.
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
for st in heads fts3; do
  case $st in heads) J=$W/julia-next/julia ;; fts3) J=$W/wt/fts3-julia/julia ;; esac
  JULIA_DEPOT_PATH=$W/wt/fts3-depot-$st:$W/.julia-depot: nice -n 10 $J --startup-file=no --project=$H/env-odecore-$st $H/profile.jl ODECore ODECore odecore-$st-$1 > $H/logs/profile-odecore-$st-$1.txt 2>&1
done
