#!/bin/bash
# random programs of recursion (cyc.jl): inference cycles of 2 to 6 functions of several shapes; a leaf or a member gets a new method, in the session or from another package's image.
#   A=<arm> tools-local/onnode.sh -c 24 -m 100G -t 1:30:00 -- bash <this> [seeds]        logs/cyc-<A><-LABEL>.log
source "$(dirname "$0")/common.sh"; n=${1:-200}; L=$H/logs/cyc-$A${LABEL:+-$LABEL}.log; export PKD=$(mktemp -d -p $TMPDIR cyc-XXXX) J H I A
one() { s=$1; $J $I/cycle/cyc.jl gen $PKD $s; for f in "" ${FACTS:---compile-by-facts=all}; do t=${f:+all}; t=${t:-product}
  timeout -k 5 600 $J $f $I/cycle/cyc.jl session $s 2>&1 | sed "s/^/$t /" >> $PKD/$s.out
  export JULIA_LOAD_PATH="$PKD:@stdlib"; $J $f -e "using Cy${s}A" > $PKD/$s.pre 2>&1; for p in B D; do $J $f -e "using Cy${s}$p" >> $PKD/$s.pre 2>&1; done
  for o in A,B B,A B,A,D A,D,B; do timeout -k 5 600 $J $f $I/cycle/cyc.jl image $s $o 2>&1 | sed "s/^/$t /" >> $PKD/$s.out; done; export JULIA_LOAD_PATH="@:@stdlib"; done; }
export -f one; F=; [ $A = plain ] && export FACTS=" "; seq 1 $n | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c "one {}"
{ header; echo "seeds 1 to $n"; cat $PKD/*.out $PKD/*.pre | grep -a "STALE\|ERROR\|signal\|rror:" | cut -c1-500 | head -${SHOW:-60}
  for t in product all; do for w in session image; do cat $PKD/*.out | grep -a "^$t SEED $w" | awk -v t=$t -v w=$w '{a += $6; s += $8; r += ($8 > 0); n++} END {printf "SUM %s, %s: runs %d, with a stale answer %d; asked %d, stale %d\n", t, w, n, r, a, s}'; done; done; } > $L; cat $L | tail -4; echo $PKD
