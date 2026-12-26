#!/bin/bash
# a script over the ports' and comp's typed modules, a process each: logs/<label>.log       [STAGE=turn] tools-local/onnode.sh -c 14 -m 100G -t 1:00:00 -- bash <this> <script.jl> <label> [grep pattern]
source "$(dirname "$0")/common.sh"; PROBE=$(realpath $1); o=$AH/logs/$2.log; T=$(mktemp -d); G=${3:-.}
P="TableCore CSVCore PlotCore Backend TraitArrayTools ODECore"; C="Uncertain RingBuffers SortedMaps Numerics TextTables Lab"
JULIA_NUM_PRECOMPILE_TASKS=8 $J --project=$ROOT/work -e 'using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations' > $T/pre 2>&1
for m in $P; do $J --project=$ROOT/work $PROBE $m > $T/$m 2>&1 & done
( export WORK=$SCRATCH/comp-work-$STAGE DB=$W/sole-depot/comp-$STAGE LOGS=$T; source $I/comp/common.sh; python3 $I/comp/setup.py $WORK $LIB; arm typed; $J --project=$PROJ -e 'using Lab, TextTables' > $T/prec 2>&1; for m in $C; do $J --project=$PROJ $PROBE $m > $T/$m 2>&1 & done; wait ) & wait
{ header; for m in $P $C; do echo "# $m"; grep -a "$G\|ERROR" $T/$m || tail -5 $T/$m; done; } > $o; rm -rf $T
