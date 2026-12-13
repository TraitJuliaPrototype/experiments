#!/bin/bash
# FT-T2: probes/odereport.jl in the settings given (heads ftt2 ftt2p).   tools-local/onnode.sh -c 4 -t 1:00:00 -- bash <this> <tag> [settings]
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
tag=$1; shift
for st in ${@:-ftt2}; do
  case $st in heads) J=$W/julia-next/julia; DEP=$W/wt/ftt2-depot-heads ;; ftt2) J=$W/wt/ftt2-julia/julia; DEP=$W/wt/ftt2-depot-ftt2 ;; ftt2p) J=$W/wt/ftt2-julia/julia; DEP=$W/wt/ftt2-depot-ftt2p ;; esac
  JULIA_DEPOT_PATH=$DEP:$W/.julia-depot: nice -n 10 $J --startup-file=no --project=$H/env-odecore-$st $H/probes/odereport.jl > $H/logs/odereport-$st-$tag.txt 2>&1
  echo "$st exit $? $(head -1 $H/logs/odereport-$st-$tag.txt)"
done
