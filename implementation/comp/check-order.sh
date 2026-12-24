#!/bin/bash
# comp: each package's kept verdict after each other one, and after all, is loaded (compose.jl).   tools-local/onnode.sh -c 24 -m 100G -t 40:00 -- bash <this>
source "$(dirname "$0")/common.sh"; python3 $H/setup.py $WORK $LIB; arm typed; o=$WORK/order; rm -rf $o; mkdir -p $o; A="Uncertain RingBuffers SortedMaps Numerics TextTables"
$J --project=$PROJ -e "using Lab" > $o/precompile 2>&1
n=0; for p in $A; do for l in $A Lab LateMember LateBase "all"; do [ $l = $p ] && continue; n=$((n+1)); x=$l; [ $l = all ] && x=$(for q in $A; do [ $q = $p ] || echo $q; done; echo Lab)
  $J --project=$PROJ $H/compose.jl $p $x > $o/$(printf %02d $n) 2>&1 & while [ $(jobs -r | wc -l) -ge ${JOBS:-12} ]; do wait -n; done; done; done; wait
{ header; grep -h "^ROW\|^   why\|^   bad\|^NOTKEPT\|^ERROR" $o/[0-9]*; } > $LOGS/order.log; grep -c "" $LOGS/order.log; grep "^ROW\|^NOTK\|^ERR" $LOGS/order.log | cut -c1-200
