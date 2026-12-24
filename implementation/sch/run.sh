#!/bin/bash
# run.sh <label> <inputs.jl> [julia options]: one session typed into a real prompt (prompt.py), as ../ux1/run.sh, in this stage's root.
#   tools-local/onnode.sh -c 4 -- wt/sch-exp/implementation/sch/run.sh target sessions/target.jl
# TRACE=1 counts what is compiled for each input. SET names the depot (default main). WORK: the project's directory.
set -u
R=/p/projects/coen/julia-trait-bound; H=$R/wt/sch-exp/implementation/sch; label=$1 file=$H/$2; shift 2
J=${JULIA:-$R/wt/ops-julia2/julia}; W=${WORK:-$R/wt/sch-root/work}; D=$R/wt/sch-depot-${SET:-main}
export JULIA_DEPOT_PATH=$D:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/sch-tmp; mkdir -p $D; cd $W
T=(); [ -n "${TRACE:-}" ] && { rm -f $H/logs/$label.trace; T=(--trace-compile=$H/logs/$label.trace --trace-compile-timing); }
{ hostname; date -Is; cat /proc/loadavg; $J -v; for r in TraitWorld TraitCSV TraitTables TraitMakie TraitDifferentialEquations; do echo "$r $(git -C $R/wt/sch-root/$r log -1 --format=%h)$(git -C $R/wt/sch-root/$r diff --quiet HEAD || echo +dirty)"; done; } > $H/logs/$label.head
python3 $H/prompt.py --log $H/logs/$label.log --tsv $H/logs/$label.tsv ${T[@]:+--trace $H/logs/$label.trace} $file -- $J --startup-file=no --project=. "${T[@]}" "$@"
