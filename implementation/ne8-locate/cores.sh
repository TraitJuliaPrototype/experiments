#!/bin/bash
# TableCore's and ODECore's entries, one process per arm of finding 355's trial (E-731), one after another.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne8l-exp/implementation/ne8-locate/cores.sh <label> none getprop constprop
source "$(dirname "$0")/common.sh"
label=$1; shift
for a in "$@"; do
  { header; echo "FTA2_TRIAL=$a"; FTA2_TRIAL=$a timeout 3000 nice -n 10 $J --project=$H/env $H/cores.jl $R/TraitTables/src/TableCore.jl tablecore odecore; echo "exit $?"; } 2>&1 | filt > "$H/logs/cores-$a-$label.log"
done
