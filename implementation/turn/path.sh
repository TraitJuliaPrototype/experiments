#!/bin/bash
# the bounds engine's verdicts of the ports' typed modules, each in a process of its own (../join/path.jl). logs/path-<label>.log
#     [STAGE=base] tools-local/onnode.sh -c 8 -m 60G -t 1:00:00 -- bash <this> <label> [module…]
source "$(dirname "$0")/common.sh"; l=$1; shift; o=$AH/logs/path-$l.log; T=$(mktemp -d); MS=${*:-TableCore CSVCore PlotCore Backend TraitArrayTools TraitIndexing ODECore}
export JULIA_NUM_PRECOMPILE_TASKS=8; $J --project=$WORK -e 'using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations' > $T/pre 2>&1
for m in $MS; do $J --project=$WORK $I/join/path.jl $m > $T/$m 2>&1 & done; wait
{ header; grep -a "Warning\|ERROR\|Info\|precompiled\|refused" $T/pre | cut -c1-300; for m in $MS; do cat $T/$m; done; } > $o; grep "^MODULE\|^ERROR" $o; rm -rf $T
