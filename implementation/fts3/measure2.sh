#!/bin/bash
# E-582 again (FT-S3 after the Opus review): warm (the check three times in one session, timed.jl, the review's probe W) and
# cold (the precompile with and without the check, gt39.jl, two runs each), TableCore and ODECore, in three settings in one
# job on one node: heads (julia-next + TraitWorld), fts3nw (the stage without the check's code in the library's image:
# JULIA_TW_NO_CHECK_PRECOMPILE=1, a depot of its own), fts3 (the stage).
#     tools-local/onnode.sh -c 4 -t 2:30:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
tag=$1
for st in ${SETTINGS:-heads fts3nw fts3}; do
  unset JULIA_TW_NO_CHECK_PRECOMPILE
  case $st in
    heads) J=$W/julia-next/julia; EV=heads; DEP=$W/wt/fts3-depot-m2heads ;;
    fts3nw) J=$W/wt/fts3-julia/julia; EV=fts3; DEP=$W/wt/fts3-depot-m2nw; export JULIA_TW_NO_CHECK_PRECOMPILE=1 ;;
    fts3) J=$W/wt/fts3-julia/julia; EV=fts3; DEP=$W/wt/fts3-depot-m2fts3 ;;
  esac
  for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
    IFS=: read lab pkg mod <<< "$l"
    E=$H/env-$lab-$EV
    export JULIA_DEPOT_PATH=$DEP:$W/.julia-depot:
    nice -n 10 $J --startup-file=no --project=$E -e "using $pkg" > /dev/null 2>&1
    nice -n 10 $J --startup-file=no --project=$E $H/timed.jl $pkg $mod 3 > $H/logs/warm-$lab-$st-$tag.txt 2>&1
    nice -n 10 $J --startup-file=no --project=$E $H/gt39.jl $pkg $mod $lab-$st > $H/logs/cold-$lab-$st-$tag.txt 2>&1
    echo "$lab $st: $(grep -c '^run' $H/logs/warm-$lab-$st-$tag.txt) warm runs, $(grep -c precompile $H/logs/cold-$lab-$st-$tag.txt) precompiles"
  done
done
