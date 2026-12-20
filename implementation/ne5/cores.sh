#!/bin/bash
# TableCore's and ODECore's entries through the bounds engine (cores.jl: ../ne2/cores.jl with the tripwire), the engine
# compiled in (SETTING=on).
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne5-exp/implementation/ne5/cores.sh <label> [tablecore] [odecore]
source "$(dirname "$0")/common.sh"
label=$1; shift
cd $H
{ header; timeout 3000 nice -n 10 $J --project=$H/env cores.jl $R/TraitTables/src/TableCore.jl ${@:-tablecore odecore}; echo "exit $?"; } 2>&1 | filt | tee "$H/logs/cores-$label.log"
