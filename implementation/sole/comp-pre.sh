#!/bin/bash
# the comp packages precompiled: what a check refuses, whole.  tools-local/onnode.sh -c 8 -m 60G -t 1:00:00 -- bash <this>       logs/comp-pre[-turn].log
source "$(dirname "$0")/common.sh"; o=$AH/logs/comp-pre-$STAGE.log; T=$(mktemp -d)
export WORK=$SCRATCH/comp-work-$STAGE DB=$W/sole-depot/comp-$STAGE LOGS=$T; source $I/comp/common.sh; python3 $I/comp/setup.py $WORK $LIB; arm typed
{ header; $J --project=$PROJ -e 'using Lab, TextTables, SortedMaps, RingBuffers' 2>&1; } > $o; rm -rf $T
