#!/bin/bash
# ne8b (E-773): keepcost.jl with ne8's environment, on this stage's library.
source "$(dirname "$0")/common.sh"
E=$DB/env-keepcost; rm -rf $E; mkdir -p $E; cp $H/../ne8/env/* $E/; sed -i "s#/[^\"]*/wt/ne8-tw#$LIB#" $E/Manifest.toml
{ header; for i in 1 2 3; do $J --project=$E $H/keepcost.jl $R/TraitTables/src/TableCore.jl; done; } > $H/logs/keepcost-$1.log 2>&1
