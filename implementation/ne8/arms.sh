#!/bin/bash
# ne8 (E-720, E-721, E-722): the probe table's arms, the settings, the cost of keeping.
#     tools-local/onnode.sh -c 8 -t 1:30:00 -m 40G -- bash wt/ne8-exp/implementation/ne8/arms.sh <label>
H=$(cd "$(dirname "$0")" && pwd); W=$(cd "$H/../../.." && pwd)
l=$1
bash $H/probe.sh image-$l > /dev/null 2>&1
FROM=source bash $H/probe.sh source-$l > /dev/null 2>&1 &
LIB=$W/ne7-tw DEPOT=$W/ne8-depot-ne7 bash $H/probe.sh before-$l > /dev/null 2>&1 &
SETTING=off DEPOT=$W/ne8-depot-off bash $H/probe.sh present-$l > /dev/null 2>&1 &
wait
SETTING=off DEPOT=$W/ne8-depot-off FROM=source bash $H/probe.sh presentsource-$l > /dev/null 2>&1 &
bash $H/settings.sh $l > /dev/null 2>&1 &
wait
bash $H/keepsize.sh $l > /dev/null 2>&1
( source $H/common.sh; { header; $J --project=$H/env $H/keepcost.jl $R/TraitTables/src/TableCore.jl; } 2>&1 | filt > $H/logs/keepcost-$l.log )
