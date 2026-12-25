#!/bin/bash
# rounds-kinds.sh: tools-local/onnode.sh -c 4 -m 24G -t 20:00 -- bash <this>
source "$(dirname "$0")/env.sh"; L=$P/logs; mkdir -p $T/work; cd $T/work
{ head_of; JULIA_DEPOT_PATH=$NEXT_DEPOT JULIA_SESSION_STORE=0 JULIA_NUM_THREADS=1 $JN --startup-file=no --project=$WORK $P/rounds-kinds.jl; } > $L/rounds-kinds.log 2>&1
