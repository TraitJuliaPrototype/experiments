#!/bin/bash
# Criterion 6: ODECore's package check, the first of a session, base and stage by turns, engine on: logs/checktime.log.
#     tools-local/onnode.sh -c 2 -m 24G -t 1:00:00 -- bash <this> [rounds]
D=$(cd "$(dirname "$0")" && pwd); o=$D/logs/checktime.log; : > $o
for i in $(seq ${1:-3}); do for a in base stage; do ( export ARM=$a; source $D/common.sh; [ $i = 1 ] && header >> $o
  $J --project=$WORK $AH/path.jl ODECore 2>&1 | grep "^MODULE" | sed "s/^/$a $i /" >> $o ); done; done; cat $o
