#!/bin/bash
# ux1's first attempt, habits and variants sessions again; the refusals a new user meets (sessions/refusals.jl); element types on the build and its base.
#   tools-local/onnode.sh -c 4 -m 32G -t 1:00:00 -- <this>
source "$(dirname "$0")/common.sh"; X=$U/frictions; rm -rf $X
{ header
for s in $I/ux1/sessions/attempt-1.jl $I/ux1/sessions/habits.jl $I/ux1/sessions/habits2.jl $I/ux1/sessions/variants.jl $H/sessions/refusals.jl; do
  n=$(basename $s .jl); workdir $X/$n; session $X/$n $s $n; echo "== $n"; cat $X/$n/$n.tsv; cp $X/$n/$n.log $L/$n.log; done
workdir $X/el; echo "== element types, the build"; (cd $X/el; $J --startup-file=no --project=. $H/eltypes.jl $H) > $L/eltypes.log 2>&1; cat $L/eltypes.log
B=$R/wt/own-julia; echo "== element types, the base julia $(git -C $B rev-parse --short=10 HEAD) with the same packages"; mkdir -p $U/depot-base
(cd $X/el; export JULIA_DEPOT_PATH=$U/depot-base:$R/.julia-depot:; $B/julia --startup-file=no --project=. $H/eltypes.jl $H) > $L/eltypes-base.log 2>&1; tail -50 $L/eltypes-base.log
header
} > $L/frictions.log 2>&1; cat $L/frictions.log
