#!/bin/bash
# comp (b): each case of the pairs in a session of its own, its body inferred (pairs-typed-callers.jl); plain: all in one session; the results compared.
#   tools-local/onnode.sh -c 16 -m 100G -t 30:00 -- bash <this>        NOENGINE=1 DSUF=-ne OUT=callers-ne: without the bounds check's engine
source "$(dirname "$0")/common.sh"; python3 $H/setup.py $WORK $LIB; o=$WORK/callers${DSUF:-}; rm -rf $o; mkdir -p $o; OUT=${OUT:-callers}
( arm plain; $J --project=$PROJ $H/pairs-typed-callers.jl > $o/plain 2> /dev/null )
arm typed; $J --project=$PROJ -e "using Uncertain, RingBuffers, SortedMaps, Numerics, TextTables" > $o/pre 2>&1; $J --project=$PROJ $H/pairs-typed-callers.jl > $o/all 2> $o/all.err &
cut -d: -f1 $o/plain | grep "^[A-Z][A-Z] " | tr ' ' _ > $o/names
while read -r n; do ( $J --project=$PROJ $H/pairs-typed-callers.jl $n > $o/one-$n 2> $o/err-$n ) & while [ $(jobs -r | wc -l) -ge ${JOBS:-15} ]; do wait -n; done; done < $o/names; wait
{ header; echo "== each case alone in its session, the lines that differ from plain"; while read -r n; do cat $o/one-$n; done < $o/names > $o/ones; diff $o/plain $o/ones; echo "== all cases in one session"; diff $o/plain $o/all; } > $LOGS/$OUT.log
echo "cases $(wc -l < $o/names)"; for w in ones all; do echo "$w: differ $(diff $o/plain $o/$w | grep -c '^> [A-Z][A-Z] ')"; done; grep "^> [A-Z]\|^==" $LOGS/$OUT.log | cut -c1-260
