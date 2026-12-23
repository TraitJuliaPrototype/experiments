#!/bin/bash
# The review of m368: one probe over many seeds, on one or more builds, K processes side by side.
#     tools-local/onnode.sh -c 24 -m 80G -t 0:40:00 -- bash <this> <prog> <first seed> <per process> <K> <build>...
# Log: logs/<prog>-<build>.log (the lines of all processes, in the seeds' order, then the sums)
source "$(dirname "$0")/env.sh"; P=$1; F=$2; N=$3; K=$4; shift 4
for b in "$@"; do use $b; L=$H/logs/$P-$b${TAG:+-$TAG}.log
  $J --startup-file=no -e 'using TraitWorld' > /dev/null 2>&1
  for k in $(seq 0 $((K - 1))); do ( timeout -k 5 ${TL:-900} nice -n 10 $J --startup-file=no --depwarn=no $H/prog/$P.jl $((F + k * N)) $N > $DEP/out/$P-$k.raw 2>$DEP/out/$P-$k.err || echo "EXIT $? process $k: $(tail -1 $DEP/out/$P-$k.err | cut -c1-200)" >> $DEP/out/$P-$k.raw ) & done; wait
  { echo "# $P seeds $F, $N each, $K processes | $(head_ $b)"; for k in $(seq 0 $((K - 1))); do cut -c1-1500 $DEP/out/$P-$k.raw; done; } > $L
  echo "# sums: $(grep "^$P:" $L | sed 's/.*errors/errors/' | tr ' ' '\n' | paste - - | awk '{s[$1]+=$2} END{for(k in s) printf "%s %d  ", k, s[k]}'), exits not 0: $(grep -c ^EXIT $L)" >> $L; echo "$b: $(tail -1 $L)"
done
