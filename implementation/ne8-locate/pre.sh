#!/bin/bash
# Question 2: a core's precompile, each a process of its own, on wt/ne8l-tw2 (E-733 to E-735).
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne8l-exp/implementation/ne8-locate/pre.sh <label> <what>…
#   what: times[:trial]    plain and with the check, the wall time of each step (FTA2_TIMES), three rounds
#         trace[:trial]    the methods Julia compiles during the check, each with its time (--trace-compile's lines)
#         profile[:trial]  the check sampled, 1 ms (bounds.jl, `profile_dump`); then classify.py
export LIB=$(cd "$(dirname "$0")/../../../.." && pwd)/wt/${TW:-ne8l-tw2} DEPOT=$(cd "$(dirname "$0")/../../../.." && pwd)/wt/ne8l-depot-pre
source "$(dirname "$0")/common.sh"
label=$1; shift
for l in tables odecore; do sed -i "s|/[^\"]*/wt/ne8l-tw2*\"|$LIB\"|" $H/env-$l/Manifest.toml; done
pre() { # env lab pkg
  ( cd $H; $J --project=$H/env-$1 -e "t = time(); Base.compilecache(Base.identify_package(\"$2\")); println(\"precompile $2: \", round(time() - t; digits = 2), \" s, ended at \", time())" 2>&1 ); }
for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
  IFS=: read lab pkg mod <<< "$l"
  $J --project=$H/env-$lab -e "using $pkg" > /dev/null 2>&1
  for w in "$@"; do
    IFS=: read what tr <<< "$w"; out=$H/logs/pre-$what${tr:+-$tr}-$lab-$label
    case $what in
      times) { header; for i in 1 2 3; do pre $lab $pkg | grep '^precompile'
                 FTA2_TRIAL=$tr FTA2_TIMES=1 JULIA_TW_PACKAGE_CHECK=$mod pre $lab $pkg | grep '^precompile\|^\[times\|^\[package'; done; } > $out.log ;;
      trace) { header; FTA2_TRIAL=$tr FTA2_NOWARN=1 JULIA_TW_TRACE_COMPILE=1 JULIA_TW_PACKAGE_CHECK=$mod pre $lab $pkg | grep 'precompile\|^\[package'; } > $out.log ;;
      profile) { header; FTA2_TRIAL=$tr FTA2_NOWARN=1 FTA2_PROFILE=$out JULIA_TW_PACKAGE_CHECK=$mod pre $lab $pkg | grep '^precompile\|^\[package'; } > $out.log ;;
    esac
  done
done
