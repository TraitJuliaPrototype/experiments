#!/bin/bash
# rounds-narrow.sh: tools-local/onnode.sh -c 4 -m 24G -t 20:00 -- bash <this>
source "$(dirname "$0")/env.sh"; L=$P/logs; mkdir -p $T/work; cd $T/work
{ head_of; for i in 1 2; do for m in base narrow; do
    JK=$m JULIA_DEPOT_PATH=$NEXT_DEPOT JULIA_SESSION_STORE=0 JULIA_NUM_THREADS=1 $JN --startup-file=no --project=$WORK $P/rounds-narrow.jl $T/used-$m.txt 2>&1 | cut -c1-2000; done; done
  echo "## the types forgotten at places, base against narrow (diff):"; diff $T/used-base.txt $T/used-narrow.txt && echo "the same"; } > $L/rounds-narrow.log 2>&1
