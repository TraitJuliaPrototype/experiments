#!/bin/bash
# E-661: TableCore's and ODECore's entries through the bounds engine (../ne2/cores.jl), the engine compiled in.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne4-exp/implementation/ne4/cores.sh <label> [tablecore] [odecore]
source "$(dirname "$0")/common.sh"
label=$1; shift
mkdir -p $H/env; cp $H/../ne3/env/Project.toml $H/env/; sed "s|$R/wt/ne3-tw|$LIB|" $H/../ne3/env/Manifest.toml > $H/env/Manifest.toml
cd $H/../ne2
{ header; timeout 3000 nice -n 10 $J --project=$H/env cores.jl $R/TraitTables/src/TableCore.jl ${@:-tablecore odecore}; echo "exit $?"; } 2>&1 | filt | tee "$H/logs/cores-$label.log"
