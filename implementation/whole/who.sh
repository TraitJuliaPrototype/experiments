#!/bin/bash
# probes/who.jl in the arm STAGE with the engine on: logs/who-<arm>.log
source "$(dirname "$0")/common.sh"; D=$TMPDIR/who-$ARM; rm -rf $D; mkdir -p $D/s $D/sample; cp $WORK/*.csv $D/; cd $D
{ header; $J --project=$WORK $AH/probes/who.jl 2>&1; echo "exit $?"; } > $AH/logs/who-$ARM.log
