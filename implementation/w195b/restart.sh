#!/bin/bash
# W-195b: the oracles' restart after a preemption (the review's restart.sh of W-195a, F5), and the heads in each .done.
# The record oracle on eleven cases of the fixed set (the corpus first), one at a time, on next, with OUT under logs/.
# Step 1 runs in a job of 1 minute, which Slurm ends as a preemption would; step 2 runs the same command again; step 3 runs
# the same OUT with julia-vanilla: the record oracle runs again and the summary's heads are vanilla's.
#     bash <this> 1|2|3      (each step a job: tools-local/onnode.sh -c 4 -m 16G -t <time> -- bash <this> <step>)
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
O=$H/../../tools/oracles
export RECORD_CASES="corpus f294-p1b f294-p5 f294-p6 f294-p6b w195a-p308 w195a-p308b c192-q5 c192-q7 fc1-p1 c192-q1" PARREC=1
case $1 in
  1|2) OUT=$H/logs/rr-restart DEPOT=wt/w195a-depot-next bash $O/oracles.sh julia-next rr-restart record ;;
  3)   OUT=$H/logs/rr-restart DEPOT=wt/w195b-depot-vanilla bash $O/oracles.sh julia-vanilla rr-restart record; cat $H/logs/rr-restart/heads.txt ;;
esac
