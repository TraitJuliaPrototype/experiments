#!/bin/bash
# E-581/E-582 (W-192 item (2b), FT-S3): the package check's profile by owner, TableCore and ODECore.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -- bash experiments/implementation/fts3/profile.sh <tag> [heads|fts3 …]
# PROFILE_WARM=1: a warm run (profile.jl). heads: julia-next + TraitWorld; fts3: wt/fts3-julia + wt/fts3-tw. Each setting its own depot (wt/fts3-depot-<setting>).
# Logs: logs/profile-<label>-<setting>-<tag>.txt
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
W=$(cd "$R/../.." && pwd)     # the workspace itself: the manifests name real paths
tag=$1; shift
for st in ${@:-heads}; do
  case $st in heads) J=$W/julia-next/julia; LIB=$W/TraitWorld ;; fts3) J=$W/wt/fts3-julia/julia; LIB=$W/wt/fts3-tw ;; esac
  for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
    IFS=: read lab pkg mod <<< "$l"
    E=$H/env-$lab-$st
    if [ $st != heads ]; then mkdir -p $E; cp $H/env-$lab-heads/Project.toml $E/; sed "s|\"$W/TraitWorld\"|\"$LIB\"|" $H/env-$lab-heads/Manifest.toml > $E/Manifest.toml; fi
    O=$H/logs/profile-$lab-$st-$tag.txt
    JULIA_DEPOT_PATH=$W/wt/fts3-depot-$st:$W/.julia-depot: nice -n 10 $J --startup-file=no --project=$E -e "using $pkg" > /dev/null 2>&1
    JULIA_DEPOT_PATH=$W/wt/fts3-depot-$st:$W/.julia-depot: nice -n 10 $J --startup-file=no --project=$E $H/profile.jl $pkg $mod $lab-$st > $O 2>&1
    echo "$lab $st exit $?: $(grep -m1 '^check:' $O)"
  done
done
