#!/bin/bash
# reports.sh <set>: part 4's rule as a report over right programs (probes/report.jl); its log logs/report.<set>.log. Sets: programs, ports, docs, comp
source /p/projects/coen/julia-trait-bound/wt/sc2-exp/implementation/sc2/env.sh; export ROOT R; set_=$1
rep() { local p=$1; shift; echo "== $*"; PROJ=$p bash $S2/j.sh $S2/probes/report.jl "$@" 2>&1 | grep -a "^HIT\|^FAILED\|^SCRIPT\|^REPORT\|^STOPPED\|ERROR" ; }
{ head_of
case $set_ in
programs) for a in hello table ode plot report; do rep $ROOT/work Main $I/w135/apps/$a.jl & done; wait; rep $ROOT/work Main TraitTables $S2/probes/target.jl;;
ports) O=TraitTables,TraitCSV,TraitMakie,TraitDifferentialEquations
  for p in TraitTables TraitCSV TraitMakie TraitDifferentialEquations; do rep $ROOT/work $O $p $ROOT/$p/test/runtests.jl > $TMPDIR/rep.$p & done
  rep $ROOT/work $O TraitTables $S2/probes/target.jl > $TMPDIR/rep.Session; wait; cat $TMPDIR/rep.{Session,TraitTables,TraitCSV,TraitMakie,TraitDifferentialEquations};;
docs) for a in intro tutorial strict; do rep $ROOT/TraitWorld Main $I/../docs-examples/$a.jl > $TMPDIR/rep.$a & done; wait; cat $TMPDIR/rep.{intro,tutorial,strict};;
comp) export JT=$R/wt/chk4-julia LIB=$R/wt/sc2-tw WORK=$R/wt/sc2-tmp/comp DB=$R/wt/sc2-depot-comp LOGS=$S2/logs; source $I/comp/common.sh; mkdir -p $WORK; python3 $H/setup.py $WORK $LIB; arm typed
  O=Main,Uncertain,RingBuffers,SortedMaps,Numerics,TextTables,Lab
  $J --project=$PROJ -e 'using Lab' > /dev/null 2>&1
  for x in "$H/ttfx.jl" "Numerics $H/typed/Numerics/test/runtests.jl" "Uncertain $H/typed/Uncertain/test/runtests.jl" $H/probes/pnb{1,2,3,4,5}.jl; do
    echo "== $x"; $J --project=$PROJ $S2/probes/report.jl $O $x 2>&1 | grep -a "^HIT\|^FAILED\|^SCRIPT\|^REPORT\|^STOPPED\|ERROR"; done;;
esac; } > $S2/logs/report.$set_.log 2>&1
