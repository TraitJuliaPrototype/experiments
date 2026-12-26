#!/bin/bash
# rounds.sh [repeats]: (b) the time of the target program's check, the modes one after another on one node, in turn; the second and third check of each process (the first compiles
# the trial). seconds: the rounds' inference, without reading and applying the notes (the trial's own code), and with them
#   tools-local/onnode.sh -c 8 -m 40G -t 1:00:00 -- bash <here>/rounds.sh 3
source "$(dirname "$0")/env.sh"; P=$W/target; mkdir -p $P/rounds; cp $R/wt/sc2-root/work/*.csv $P/rounds/; cd $P/rounds; head_of
for i in $(seq ${1:-3}); do for m in base live base+nm live+nm pre; do mode_of $m; BUILD=0 $J --startup-file=no --project=$P/env $H/target.jl $P/rounds > out 2>&1
  echo "== $m run $i load $(cut -d' ' -f1 /proc/loadavg)"; grep "^MEM.*|round\|^CHECK" out | cut -c1-250; done; done
