#!/bin/bash
# the ports with the mark on the variables of their fully typed modules, on the trial's Julia: A (ports_A.patch: marks only), B (ports_B.patch: what the package writes instead).
# Julia's compiled files carry no mark of the trial, so each has a depot of its own.   tools-local/onnode.sh -c 32 -m 120G -t 1:00:00 -- <this>
source /p/projects/coen/julia-trait-bound/env.sh > /dev/null 2>&1; ulimit -c 0; O=/p/tmp/$USER/tw/one; A=$(cd "$(dirname "$0")" && pwd); L=$A/../logs
export JULIA_PKG_OFFLINE=true TMPDIR=$O/tmp JULIA_SESSION_STORE=0; J="$O/dtrial/julia --startup-file=no"
one() { n=$1; Q=$O/$2; export JULIA_DEPOT_PATH=$O/depot-$n:/p/projects/coen/julia-trait-bound/.julia-depot:
  JULIA_NUM_PRECOMPILE_TASKS=10 $J --project=$Q/work -e 'using TraitTables, TraitCSV, TraitMakie' > $L/dports_$n.log 2>&1; echo "load exit $?" >> $L/dports_$n.log
  for p in TraitTables TraitCSV TraitMakie; do ( cd $Q/$p; $J --project=$Q/$p -e 'using Pkg; Pkg.test(; julia_args = `--check-bounds=auto`)' > $O/tmp/$n.$p.log 2>&1; echo "$p test exit $?" >> $O/tmp/$n.$p.log ) & done
  ( T=$(mktemp -d); cp $Q/work/*.csv $T; cd $T; WALK_OUT= $J --project=$Q/work $A/../walk_session.jl $A/../steps.jl > $O/tmp/$n.steps.log 2>&1; echo "steps exit $?" >> $O/tmp/$n.steps.log; rm -rf $T ) & wait
  for p in TraitTables TraitCSV TraitMakie steps; do echo "=== $p"; cat $O/tmp/$n.$p.log; done >> $L/dports_$n.log; }
for a in ${@:-A:droot B:droot2}; do one ${a%:*} ${a#*:} & done; wait; grep -H "exit" $L/dports_?.log
