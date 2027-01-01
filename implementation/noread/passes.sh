#!/bin/bash
# every entry of the twelve modules (the ports' six typed modules, comp's six packages), checked in one process each (../engrev/checkpoint/count.jl): the verdict, its rows, its faults.
#   KIND="port comp" PRE=<a file read first> OUT=<dir>   tools-local/onnode.sh -c 12 -m 60G -t 1:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); source $H/common.sh; O=${OUT:-$S/passes}; mkdir -p $O; rm -f $O/*.log; header > $O/head
C=$H/count.jl
if [[ "${KIND:-port comp}" = *port* ]]; then for m in TableCore CSVCore PlotCore Backend TraitArrayTools ODECore; do $J --project=$WORK $C port $m > $O/port-$m.log 2>&1 & done; fi
[[ "${KIND:-port comp}" = *comp* ]] && ( comp_work; for p in Uncertain RingBuffers SortedMaps Numerics TextTables Lab; do $J --project=$WC/env-typed-turn-tw $C comp $p > $O/comp-$p.log 2>&1 & done; wait )
wait
grep -h "^MODULE\|^ERROR\|LoadError" $O/*.log | cut -c1-300
