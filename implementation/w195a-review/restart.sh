#!/bin/bash
# W-195a review: the oracles' restart after a preemption. The record oracle on eleven cases of the fixed set (the corpus first), one at
# a time, on next, with OUT under logs/. Step 1 runs in a job of 1 minute, which Slurm ends as a preemption
# would (every process of the job); step 2 runs the same command again; step 3 is a clean run in another OUT; step 4
# runs the same OUT with julia-vanilla, whose record oracle is `.done` already.
#     bash <this> 1|2|3|4      (each step a job of its own: see the README)
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
O=$H/../../tools/oracles
export RECORD_CASES="corpus f294-p1b f294-p5 f294-p6 f294-p6b w195a-p308 w195a-p309 c192-q5 c192-q7 fc1-p1 c192-q1" PARREC=1 DEPOT=wt/w195a-review-depot/next-oracles
case $1 in
  1|2) OUT=$H/logs/rr-restart bash $O/oracles.sh julia-next rr-restart record ;;
  3)   OUT=$H/logs/rr-clean bash $O/oracles.sh julia-next rr-clean record ;;
  4)   OUT=$H/logs/rr-restart bash $O/oracles.sh julia-vanilla rr-restart record; cat $H/logs/rr-restart/heads.txt ;;
esac
