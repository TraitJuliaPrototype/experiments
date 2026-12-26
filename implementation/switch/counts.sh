#!/bin/bash
# counts.jl over the ports' typed modules and comp's packages. logs/counts-<label>.log     [STAGE=base] tools-local/onnode.sh -c 12 -m 60G -t 1:00:00 -- bash <this> <label>
source "$(dirname "$0")/common.sh"; o=$AH/logs/counts-$1.log; T=$(mktemp -d)
for m in TableCore CSVCore PlotCore Backend TraitArrayTools TraitIndexing ODECore; do $J --project=$WORK $AH/counts.jl TraitTables,TraitCSV,TraitMakie,TraitDifferentialEquations $m > $T/a$m 2>&1 & done; wait
LN=$(basename $LIB); export JULIA_DEPOT_PATH=$W/switch-comp-depot/typed-$LN:$R/.julia-depot: JULIA_LOAD_PATH="@:$I/ne10/prefs-on:$W/switch-comp-work/env-real:@stdlib"
for p in Uncertain RingBuffers SortedMaps Numerics TextTables Lab; do $J --project=$W/switch-comp-work/env-typed-$LN $AH/counts.jl $p $p > $T/b$p 2>&1 & done; wait
{ header; cat $T/a* $T/b*; } > $o; grep "^MODULE\|ERROR" $o; rm -rf $T
