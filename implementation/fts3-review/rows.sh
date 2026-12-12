#!/bin/bash
# The review of FT-S3: the must-refuse rows of the review (and Z1 to Z4), with the check that stops at a declaration on
# (the stage's build) and off (`_MODULAR[] = false`, the stage's control), on julia fts3 and TraitWorld fts3.
#     tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> <label> [row ids…]
R=/p/projects/coen/julia-trait-bound; E=$(cd "$(dirname "$0")/../.." && pwd); label=$1; shift; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1
J=$R/wt/fts3-julia/julia; LIB=$R/wt/fts3-tw; MR=$E/implementation/must-refuse
export JULIA_DEPOT_PATH=$R/wt/fts3-review-depot:$R/wt/fts3-depot:$R/.julia-depot:
L=$E/implementation/fts3-review/logs/rows-$label.log
ids="${@:-Z1 Z2 Z3 Z4 Z5 Z5b Z6 Z7 Z7n Z8 Z8b Z9 Z10}"
echo "# rows $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/fts3-julia log -1 --format=%h) TraitWorld $(git -C $LIB log -1 --format=%h) experiments $(git -C $E log -1 --format=%h)" > $L
echo "## the stop on" >> $L
nice -n 10 $J --startup-file=no --project=$LIB $MR/run.jl -v $ids >> $L 2>&1
echo "## the stop off (control)" >> $L
nice -n 10 $J --startup-file=no --project=$LIB $MR/run_ctl.jl -v $ids >> $L 2>&1

echo "## probe S (the surface's name check)" >> $L
nice -n 10 $J --startup-file=no --project=$LIB $E/implementation/fts3-review/probe_surface.jl >> $L 2>&1
tail -20 $L
