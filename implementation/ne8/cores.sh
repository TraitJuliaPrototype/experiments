#!/bin/bash
# TableCore's and ODECore's entries through the bounds engine (cores.jl: ../ne6/cores.jl with the splits read; ../ne5/cores.jl with the frames read past the
# edges and the predicate's undecided answers), the engine compiled in (SETTING=on); RUNNER=ctl_cores_ne5.jl: ne5's
# predicate restored (the tripwire's control).
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne8-exp/implementation/ne8/cores.sh <label> [tablecore] [odecore]
source "$(dirname "$0")/common.sh"
label=$1; shift
cd $H
{ header; timeout 3000 nice -n 10 $J --project=$H/env ${RUNNER:-$H/cores.jl} $R/TraitTables/src/TableCore.jl ${@:-tablecore odecore}; echo "exit $?"; } 2>&1 | filt | tee "$H/logs/cores-$label.log"
# (an error of the engine's own hides behind "not yet")
n=$(grep -cE "$OWN_ERRORS" "$H/logs/cores-$label.log"); echo "the engine's own errors: $n" | tee -a "$H/logs/cores-$label.log"; [ "$n" = 0 ]
