#!/bin/bash
# the last checks on the final build: the two gates as the oracles run them, what loading FillArrays ends, `price`'s table of prints (next and cycle).    tools-local/onnode.sh -c 8 -m 40G -t 40:00 -- bash <this>
source "$(dirname "$0")/common.sh"; L=$H/logs/last.log
{ header; for g in "n241_compiler_asks_classed.jl $I" "n341_build_from_facts_session.jl $LIB"; do set -- $g; echo "== $1"; env -u JULIA_LOAD_PATH $J --project=$2 $I/gates/$1 2>&1 | cut -c1-300 | tail -12; done; } > $L
mkdir -p $H/logs/ends; bash $H/ends.sh "next cycle plain" FillArrays > /dev/null 2>&1; for a in next cycle plain; do cp $W/cycle-tmp/ends/$a.log $H/logs/ends/fill-$a.log; echo "== ends, FillArrays, $a"; grep -a -i "ended\|pieces\|compiler" $H/logs/ends/fill-$a.log | head -8 | cut -c1-200; done >> $L
cat $L
