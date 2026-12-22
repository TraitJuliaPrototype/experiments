#!/bin/bash
# ne7, E-701 (the new rows before and after the fix, and the present check) and E-703's probe (finding 345). One job.
#     tools-local/onnode.sh -c 4 -t 1:30:00 -m 24G -- bash wt/ne7-exp/implementation/ne7/batch2.sh <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../../.." && pwd); l=$1
LIB=$R/wt/ne6-tw DEPOT=$R/wt/ne6-depot bash $H/rows.sh before-$l rx e7
bash $H/rows.sh new-$l rx e7
SETTING=off bash $H/rows.sh present-$l rx e7
source $H/common.sh
{ header; timeout 2400 nice -n 10 $J --project=$H/env $H/dbg/f345.jl; echo "exit $?"; } 2>&1 | filt > $H/logs/f345-$l.log
tail -30 $H/logs/f345-$l.log
