#!/bin/bash
# the bounds engine's verdicts (engine on): the four modules of the session's packages, ODECore, TraitArrayTools and TraitIndexing, each module in a process of its own
# side by side (a module's check asks its dependencies' first). logs/path-<label>.log      tools-local/onnode.sh -c 8 -m 60G -t 1:00:00 -- bash <this> <label> [module…]
export ENGINE=on; source "$(dirname "$0")/common.sh"; l=$1; shift; o=$AH/logs/path-$l.log; T=$(mktemp -d); MS=${*:-TableCore CSVCore PlotCore Backend TraitArrayTools TraitIndexing ODECore}
export JULIA_NUM_PRECOMPILE_TASKS=8; $J --project=$WORK -e 'using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations' > $T/pre 2>&1
for m in $MS; do $J --project=$WORK $AH/path.jl $m > $T/$m 2>&1 & done; wait
{ header; grep -a "Warning\|ERROR\|Info\|precompiled" $T/pre | cut -c1-300; for m in $MS; do cat $T/$m; done; } > $o; grep "^MODULE\|^ERROR" $o; rm -rf $T
