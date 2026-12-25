#!/bin/bash
# serve.jl on a node.   tools-local/onnode.sh -c 2 -m 24G -t 8:00:00 -- [env ARM=base] bash wt/ode-exp/implementation/ode/serve.sh <name>;  q.sh <name> <file.jl>: a question, its answer
source "$(dirname "$0")/common.sh"; S=$W/ode-tmp/srv-$1; rm -rf $S; mkdir -p $S; echo $SLURM_JOB_ID > $S/job; header > $S/log; exec $J --project=$WORK $AH/serve.jl $S >> $S/log 2>&1
