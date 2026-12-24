#!/bin/bash
# comp: check.jl over the typed packages (or those named), each in a process of its own.  tools-local/onnode.sh -c 12 -m 60G -t 30:00 -- bash <this> <label> [package…]
source "$(dirname "$0")/common.sh"; python3 $H/setup.py $WORK $LIB; l=$1; shift; P=${*:-Uncertain RingBuffers SortedMaps Numerics TextTables Lab}; arm typed
{ header; $J --project=$PROJ -e "using TraitWorld"; } > $H/logs/check-$l.log 2>&1
for p in $P; do $J --project=$PROJ $H/check.jl $p > $WORK/check-$l-$p.out 2>&1 & done; wait
for p in $P; do echo "=== $p"; cat $WORK/check-$l-$p.out; done >> $H/logs/check-$l.log
grep "^MODULE\|^LOADERR\|^ERROR" $H/logs/check-$l.log | cut -c1-400
