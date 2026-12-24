#!/bin/bash
# comp's pairs, each case inferred from a caller (comp/callers.sh, pairs-typed-callers.jl), on a julia tree: JT=<tree> OUT=<log>.   tools-local/onnode.sh -c 16 -m 100G -t 1:00:00 -- bash <this>
source "$(dirname "$0")/common.sh"; [ -d $WORK/env-typed-$LN ] || python3 $C/setup.py $WORK $LIB; o=$WORK/pairs-$OUT; rm -rf $o; mkdir -p $o; DB=$DB/$(basename $JT)
( arm plain; $J --project=$PROJ $C/pairs-typed-callers.jl > $o/plain 2> /dev/null )
arm typed; $J --project=$PROJ -e "using Uncertain, RingBuffers, SortedMaps, Numerics, TextTables" > $o/pre 2>&1; $J --project=$PROJ $C/pairs-typed-callers.jl > $o/all 2> $o/all.err &
cut -d: -f1 $o/plain | grep "^[A-Z][A-Z] " | tr ' ' _ > $o/names
while read -r n; do ( $J --project=$PROJ $C/pairs-typed-callers.jl $n > $o/one-$n 2> $o/err-$n ) & while [ $(jobs -r | wc -l) -ge ${JOBS:-15} ]; do wait -n; done; done < $o/names; wait
{ header; echo "== each case alone in its session, the lines that differ from plain"; while read -r n; do cat $o/one-$n; done < $o/names > $o/ones; diff $o/plain $o/ones; echo "== all cases in one session"; diff $o/plain $o/all
echo "cases $(wc -l < $o/names)"; for w in ones all; do echo "$w: differ $(diff $o/plain $o/$w | grep -c '^> [A-Z][A-Z] ')"; done; } > $LOGS/$OUT.log
