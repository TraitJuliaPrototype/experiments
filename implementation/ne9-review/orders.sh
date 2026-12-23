#!/bin/bash
# ne9-review: orders.jl in P parts: LIB=… tools-local/onnode.sh -c 12 -m 60G -t 40:00 -- bash …/orders.sh <label> <programs a part>
source "$(dirname "$0")/common.sh"; cd $RH; l=$(basename $LIB); P=${P:-12}; f=${F:-orders}
$J --project=$LIB -e 'using TraitWorld'
for p in $(seq $P); do { timeout 1500 $J --project=$LIB $f.jl $p $2; echo "exit $?"; } > logs/tmp-$f-$1-$l-$p.log 2>&1 & done; wait
{ header; for p in $(seq $P); do cat logs/tmp-$f-$1-$l-$p.log; done; } > logs/$f-$1-$l.log; rm logs/tmp-$f-$1-$l-*.log
grep "^orders\|^exit [1-9]\|ERROR" logs/$f-$1-$l.log | head -30
