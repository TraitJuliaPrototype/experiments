#!/bin/bash
# The review of FT-S1 (2026-12-12): the new rows, the probes and the profile, on FT-S1's trees and on the current heads.
#     tools-local/onnode.sh -c 4 -t 0:45:00 -- bash <this dir>/run.sh <what> <tag>      what: rows | probes | profile
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
what=$1; tag=$2
for st in fts1 heads; do
  case $st in heads) J=$R/julia-next/julia; LIB=$R/TraitWorld; D=$R/wt/fts1-depot-heads ;; fts1) J=$R/wt/fts1-julia/julia; LIB=$R/wt/fts1-tw; D=$R/wt/fts1-depot-fts1 ;; esac
  export JULIA_DEPOT_PATH=$D:$R/.julia-depot:
  case $what in
    diag)    [ $st = fts1 ] && nice -n 10 $J --startup-file=no --project=$LIB $H/diag.jl ${DIAG:-X1 X2 X7 X8 X10 X16 X18} > $H/logs/diag-$st-$tag.log 2>&1 ;;
    rows)    nice -n 10 $J --startup-file=no --project=$LIB $H/run.jl -v > $H/logs/rows-$st-$tag.log 2>&1 ;;
    probes)  nice -n 10 $J --startup-file=no --project=$LIB $H/probes.jl 40 > $H/logs/probes-$st-$tag.log 2>&1 ;;
    profile) [ $st = fts1 ] && nice -n 10 $J --startup-file=no --project=$R/experiments/implementation/fts1/env-odecore-$st $H/profile_odecore.jl > $H/logs/profile-$st-$tag.log 2>&1 ;;
  esac
  echo "$what $st exit $?"
done
