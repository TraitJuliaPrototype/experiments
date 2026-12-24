#!/bin/bash
# one session typed into a real prompt (ux1's `prompt.py`), on the stage's build and library: session.sh <label> <inputs.jl>
#   tools-local/onnode.sh -c 4 -- bash wt/err-exp/implementation/err/session.sh attempt-2 wt/err-exp/implementation/ux1/sessions/attempt-2.jl
source /p/projects/coen/julia-trait-bound/wt/err-exp/implementation/err/env.sh
label=$1 file=$(realpath $2); mkdir -p $EH/logs; w=$(dirname $WORK)/run-$label; rm -rf $w; cp -r $WORK $w; cd $w
head_of > $EH/logs/$label.head
# (its own history: a build replays the inputs of every session that shares the file, finding 761)
export JULIA_HISTORY=$w/history.jl
python3 $EH/../ux1/prompt.py --log $EH/logs/$label.log --tsv $EH/logs/$label.tsv $file -- $J --startup-file=no --project=.
