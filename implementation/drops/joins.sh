#!/bin/bash
# The memberships each real load declares, by what existed before the declaring package (joins.jl): the loads of lost.sh.
#   A=base|stage [P=main|ode] tools-local/onnode.sh -c 8 -m 60G -t 1:30:00 -- bash joins.sh
source "$(dirname "$0")/common.sh"; L=$H/logs/joins-$A${LABEL:+-$LABEL}-$P.log; header > $L; T=$TMPDIR
[ $P = main ] && { CW=$R/wt/ends-comp-work; TL="@:$R/wt/drops-exp/implementation/ne10/prefs-on:$CW/env-real:@stdlib"; }
run() { n=$1; shift; { echo "== $n"; "$@" 2>&1 | cat; } > $T/joins-$A${LABEL:+-$LABEL}-$P-$n.out; }
$J --project=$WORK -e 'using TraitWorld, TraitDifferentialEquations, TraitTables, TraitCSV, TraitMakie' > /dev/null 2>&1
run ports-1 $J --project=$WORK $H/joins.jl TraitWorld,TraitCSV,TraitTables,TraitMakie,TraitDifferentialEquations &
run ports-2 $J --project=$WORK $H/joins.jl TraitWorld,TraitDifferentialEquations,TraitMakie,TraitTables,TraitCSV &
if [ $P = main ]; then
  ( export JULIA_LOAD_PATH="$TL"; X=$CW/env-typed-ends-tw; $J --project=$X -e 'using Lab, TextTables, SortedMaps, RingBuffers, Numerics, Uncertain' > $T/joins-comp-pre.out 2>&1
    run comp-1 $J --project=$X $H/joins.jl TraitWorld,RingBuffers,SortedMaps,TextTables,Numerics,Uncertain,Lab
    run comp-2 $J --project=$X $H/joins.jl TraitWorld,Uncertain,Numerics,TextTables,SortedMaps,RingBuffers,Lab ) &
fi
wait; for n in ports-1 ports-2 comp-1 comp-2; do [ -f $T/joins-$A${LABEL:+-$LABEL}-$P-$n.out ] && cat $T/joins-$A${LABEL:+-$LABEL}-$P-$n.out >> $L; done; true
