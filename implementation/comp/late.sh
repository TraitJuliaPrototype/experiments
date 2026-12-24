#!/bin/bash
# comp (d): the packages loaded in several orders, then later packages: instances ended and compiled again, in each arm (late.jl).
#   tools-local/onnode.sh -c 12 -m 80G -t 40:00 -- bash <this> [arm…]
source "$(dirname "$0")/common.sh"; python3 $H/setup.py $WORK $LIB; o=$WORK/late; rm -rf $o; mkdir -p $o; ARMS=${*:-typed plain vanilla}; REAL="InlineStrings OffsetArrays DataStructures IntervalSets FillArrays"
for a in $ARMS; do ( arm $a; $J --project=$PROJ -e "using Lab, LateMember, LateBase"; $J --project=$PROJ -e "using $(echo $REAL | tr ' ' ,)" ) > $o/pre-$a 2>&1 & done; wait
run() { a=$1; n=$2; ORDER="$3"; shift 3; arm $a; echo "== $a $n: ${ORDER} | $*"; export ORDER TRACE=$o/trace-$a-$n; $J --project=$PROJ --trace-compile=$TRACE $H/late.jl $* 2>&1 | grep -v "^┌\|^│\|^└"; }
for a in $ARMS; do n=0
  while IFS='|' read -r ord late; do n=$((n+1)); run $a $n "$ord" $late > $o/r-$a-$n & while [ $(jobs -r | wc -l) -ge ${JOBS:-10} ]; do wait -n; done; done <<X
Lab|LateMember
Lab|LateBase
Lab|InlineStrings
Lab|OffsetArrays
Lab|DataStructures
Lab|IntervalSets
Lab|FillArrays
Uncertain RingBuffers SortedMaps Numerics TextTables Lab|LateMember LateBase
TextTables Numerics SortedMaps RingBuffers Uncertain Lab|LateBase LateMember
LateBase LateMember Lab|InlineStrings
InlineStrings OffsetArrays DataStructures IntervalSets FillArrays LateBase Lab|LateMember
X
done; wait
{ header; for a in $ARMS; do head -c 3000 $o/pre-$a; for n in 1 2 3 4 5 6 7 8 9 10 11; do cat $o/r-$a-$n; done; done; } > $LOGS/late.log; grep "^==\|^LOADED\|^FIRST\|^LATE\|ERROR" $LOGS/late.log
