#!/bin/bash
# permute.jl with seeds 0 to N, per arm (typed: our julia and the library; plain: the plain twins on it; vanilla).   tools-local/onnode.sh -c 16 -m 100G -t 1:00:00 -- bash <this>
set -e; source "$(dirname "$0")/common.sh"; OUT=${OUT:-permute}; o=$WORK/$OUT; rm -rf $o; mkdir -p $o; N=${N:-9}
for a in ${ARMS:-typed plain vanilla}; do arm $a; $J --project=$PROJ -e "using Uncertain, RingBuffers, SortedMaps, Numerics, TextTables" > $o/pre-$a 2>&1
  for s in $(seq 0 $N); do $J --project=$PROJ $D/permute.jl $s > $o/$a-$s 2> $o/$a-$s.err & done; wait
  for i in $(seq 1 30); do $J --project=$PROJ $D/permute.jl 0 $i > $o/$a-alone-$i 2>> $o/$a-alone.err & [ $((i % 15)) = 0 ] && wait; done; wait; done
python3 $D/permute.py $o ${ARMS:-typed plain vanilla} > $o/table; { header; cat $o/table; } > $LOGS/$OUT.log
