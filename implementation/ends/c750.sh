#!/bin/bash
# finding 750's programs on one tree.   A=base|stage tools-local/onnode.sh -c 4 -- c750.sh
H=$(dirname "$0"); for w in a b c; do W=$w LABEL=$w $H/run1.sh late-cell3.jl > /dev/null; done; for p in late-cell late-cell2 shapes; do $H/run1.sh $p.jl > /dev/null; done
JULIA_MEMBERSHIP_REPLAY_LOG=1 $H/run1.sh trace.jl > /dev/null
