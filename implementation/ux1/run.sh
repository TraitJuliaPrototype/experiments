#!/bin/bash
# one session, typed into a real prompt: run.sh <label> <inputs.jl> [julia options...]
# from a compute node: tools-local/onnode.sh -c 4 -- wt/ux1-exp/implementation/ux1/run.sh attempt-1 sessions/attempt-1.jl
# SET=off (as shipped) or on (the bounds engine): each has its depot. ENVDIR: the project. TRACE=1 counts what is compiled.
set -u
R=/p/projects/coen/julia-trait-bound; H=$R/wt/ux1-exp/implementation/ux1; label=$1 file=$H/$2; shift 2
SET=${SET:-off}; J=${JULIA:-$R/wt/ops-julia2/julia}
W=${WORK:-$R/wt/ux1-root/work}; [ "$SET" = on ] && W=${WORK:-$R/wt/ux1-root/work-on}
export JULIA_DEPOT_PATH=${DEPOT:-$R/wt/ux1-depot-$SET:$R/.julia-depot} JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/ux1-tmp
mkdir -p $TMPDIR; cd $W
T=(); [ -n "${TRACE:-}" ] && { rm -f $H/logs/$label.trace; T=(--trace-compile=$H/logs/$label.trace --trace-compile-timing); }
{ hostname; date -Is; cat /proc/loadavg; $J -v; for r in TraitWorld TraitCSV TraitTables TraitMakie TraitDifferentialEquations; do echo "$r $(git -C $R/wt/ux1-root/$r log -1 --format=%h)"; done; } > $H/logs/$label.head
python3 $H/prompt.py --log $H/logs/$label.log --tsv $H/logs/$label.tsv ${T[@]:+--trace $H/logs/$label.trace} $file -- $J --startup-file=no --project=. "${T[@]}" "$@"
