#!/bin/bash
# The regression control of the cost (E-691): ne5's engine (TraitWorld 333f358, wt/ne5r-tw) through ../ne5/cores.jl on the
# same julia, in its own depot, so that the warm cost per entry of the two engines is read on one node at one time.
#     tools-local/onnode.sh -c 4 -t 0:58:00 -m 24G -- bash wt/ne6-exp/implementation/ne6/cores-ne5.sh <label>
source "$(dirname "$0")/common.sh"
LIB=$R/wt/ne5r-tw
DEPOT=$R/wt/ne5r-depot-next; export JULIA_DEPOT_PATH=$DEPOT:$R/.julia-depot:
cd $H/../ne5
{ header; echo "(ne5's engine, ../ne5/cores.jl, environment ../ne5-review/env)"; timeout 3000 nice -n 10 $J --project=$H/../ne5-review/env cores.jl $R/TraitTables/src/TableCore.jl ${@:2}; echo "exit $?"; } 2>&1 | filt | tee "$H/logs/cores-ne5-$1.log"
