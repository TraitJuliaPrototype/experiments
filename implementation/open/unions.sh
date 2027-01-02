#!/bin/bash
# unions.jl over the twelve modules, the library's own trait code and the usual programs, a process each; the counts: unions.py logs/unions
#   KIND="port comp lib programs" N=<processes for the programs> OUT=<dir>    tools-local/onnode.sh -c 24 -m 110G -t 2:00:00 -- bash <this>
source "$(dirname "$0")/common.sh"; O=${OUT:-$S/unions}; mkdir -p $O; K=${KIND:-port comp lib programs}; N=${N:-10}; header > $O/head-${K%% *}; U=$H/unions.jl
if [[ "$K" = *port* ]]; then for m in TableCore CSVCore PlotCore Backend TraitArrayTools ODECore; do $J --project=$WORK $U port $m > $O/port-$m.tsv 2> $O/port-$m.err & done; fi
[[ "$K" = *lib* ]] && $J --project=$LIB $U lib > $O/lib.tsv 2> $O/lib.err &
if [[ "$K" = *programs* ]]; then for i in $(seq 0 $((N - 1))); do $J --project=$LIB $U programs $i $N > $O/programs-$i.tsv 2> $O/programs-$i.err & done; fi
[[ "$K" = *comp* ]] && ( comp_work; for p in Uncertain RingBuffers SortedMaps Numerics TextTables Lab; do $J --project=$WC/env-typed-turn-tw $U comp $p > $O/comp-$p.tsv 2> $O/comp-$p.err & done; wait )
wait
for f in $O/*.tsv; do [ "$(tail -n 1 $f)" = DONE ] || { echo "NOT DONE $f"; tail -n 3 ${f%.tsv}.err; }; done
