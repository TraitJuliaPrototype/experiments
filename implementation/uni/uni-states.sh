#!/bin/bash
# do the first readings stay? stage sole's states.jl over the twelve modules on this library: logs/states-uni.log, then the difference to sole's own log
#     tools-local/onnode.sh -c 12 -m 100G -t 40:00 -- <this>
source "$(dirname "$0")/common.sh"; T=$(mktemp -d); o=$AH/logs/states-uni.log; SO=$I/sole
P="TableCore CSVCore PlotCore Backend TraitArrayTools ODECore"; C="Uncertain RingBuffers SortedMaps Numerics TextTables Lab"
for m in $P; do $J --project=$ROOT/work $SO/states.jl $m > $T/$m 2>&1 & done
( source $AH/comp.sh; for m in $C; do $J --project=$PROJ $SO/states.jl $m > $T/$m 2>&1 & done; wait ) & wait
f() { grep -a "^STATES\|^FAILS\|^OTHER\|^LACKS\|ERROR" $1 | sed 's/	check [0-9.]* s.*//'; }
{ header; for m in $P $C; do echo "# $m"; grep -a "^STATES\|^FAILS\|^OTHER\|^LACKS\|ERROR" $T/$m || tail -5 $T/$m; done
  echo "== the difference to sole/logs/states-sole.log, times left out (nothing: none)"; diff <(for m in $P $C; do f $T/$m; done) <(f $SO/logs/states-sole.log) && echo none; } > $o; rm -rf $T
