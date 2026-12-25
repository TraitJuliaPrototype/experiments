#!/bin/bash
# chains.jl, each case in a session of its own, under a limit of TL seconds.   onnode.sh -c 16 -m 80G -t 40:00 -- env ARMS="base.facts stage.facts" bash <this> <out>
source "$(dirname "$0")/common.sh"; o=$W/chains-$1; rm -rf $o; mkdir -p $o
C="wrap gen genc alt1 mut1 comp fix tup va kw kwf typ two nest mapmap $(echo cps{1..10}) $(echo held{1..10}) $(echo thru{1..6}) $(echo flat{1..10}) $(echo data{1..10})"
for a in ${ARMS:-base.facts stage.facts stage.plain}; do tree ${a%.*}; X=; [ ${a#*.} = verdict ] && { pk comp; X="--project=$P"; }; for c in ${CASES:-$C}; do
  ( ulimit -v 40000000; timeout -k 5 ${TL:-120} $J $X ${PATCH:+-L $PATCH} $H/chains.jl ${a#*.} $c > $o/$a-$c 2>&1; e=$?; [ $e = 0 ] || echo "CHAIN ${a#*.} $c EXIT $e (124: over ${TL:-120} s)" >> $o/$a-$c ) &
  while [ $(jobs -r | wc -l) -ge ${JOBS:-16} ]; do wait -n; done; done; done; wait
{ header; for a in ${ARMS:-base.facts stage.facts stage.plain}; do echo "== $a"; for c in ${CASES:-$C}; do grep "^CHAIN\|^ERROR" $o/$a-$c | cut -c1-200; done; done; } > $H/logs/chains-$1.log
