#!/bin/bash
# count.jl over the modules, a process each: logs/count-<label>.log     tools-local/onnode.sh -c 14 -m 110G -t 1:00:00 -- <this> <label>
source "$(dirname "$0")/common.sh"; l=$1; s=${2:-count.jl}; T=$(mktemp -d); o=$AH/logs/${s%.jl}-$l.log
P="TableCore CSVCore PlotCore Backend TraitArrayTools"; C="RingBuffers SortedMaps TextTables Lab"      # (ODECore, Numerics, Uncertain: uni-part.sh)
for m in $P; do $J --project=$ROOT/work $AH/$s $m > $T/$m 2>&1 & done
( source $AH/comp.sh; for m in $C; do $J --project=$PROJ $AH/$s $m > $T/$m 2>&1 & done; wait ) & wait
{ header; for m in $P $C; do echo "# $m"; cat $T/$m; done; } > $o; rm -rf $T
