#!/bin/bash
# calls.jl over the twelve modules, a process each: logs/calls/<module>.log     tools-local/onnode.sh -c 14 -m 110G -t 1:00:00 -- <this> [module…]
source "$(dirname "$0")/common.sh"; mkdir -p $AH/logs/calls; one() { { header; $J --project=$1 $AH/calls.jl $2; } > $AH/logs/calls/$2.log 2>&1; }
for m in ${@:-TableCore CSVCore PlotCore Backend TraitArrayTools ODECore Uncertain RingBuffers SortedMaps Numerics TextTables Lab}; do
  case $m in TableCore|CSVCore|PlotCore|Backend|TraitArrayTools|ODECore) one $ROOT/work $m & ;; *) ( source $AH/comp.sh; one $PROJ $m ) & ;; esac
done; wait; grep -H "^MODULE\|ERROR" $AH/logs/calls/*.log | cut -c1-300
