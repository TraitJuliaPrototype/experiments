#!/bin/bash
# ../ne5/cores.jl (TableCore's and ODECore's entries through the bounds engine, with the tripwire) on the review's trees:
# JT=<julia tree> (default wt/ne3-julia), the library wt/ne5r-tw (env/), the engine compiled in.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne5r-exp/implementation/ne5-review/cores.sh <label>
source "$(dirname "$0")/common.sh"
label=$1; shift
cd $H/../ne5
{ header; timeout 3000 nice -n 10 $J --project=$H/env cores.jl $R/TraitTables/src/TableCore.jl ${@:-tablecore odecore}; echo "exit $?"; } 2>&1 | filt > "$H/logs/cores-$label.log"
grep '^TableCore\|^ODECore' "$H/logs/cores-$label.log" | cut -c1-250
