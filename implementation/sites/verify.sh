#!/bin/bash
# part 2, its correctness: every hit of a non-concrete entry at a call site against the lookup (probes/verify.patch in the runtime of wt/sites-verify), over the random programs of `edge`, `drops` and `cycle`, and the programs.
#   A=sites-verify tools-local/onnode.sh -c 20 -m 100G -t 3:00:00 -- bash <this>      logs/verify.log. The gates are the oracle `gates` on that tree with JULIA_SITE_VERIFY set.
source "$(dirname "$0")/common.sh"; V=$TMPDIR/verify; mkdir -p $V
sum() { echo "$1	processes $(grep -c verified $V/$1), hits verified $(awk '/verified/ {s += $1} END {print s}' $V/$1), wrong $(awk '/verified/ {s += $4} END {print s}' $V/$1), mismatches printed $(grep -c MISMATCH $V/$1)"; }
export -n JULIA_SITE_VERIFY
{ header
for t in edge-rand drops-rand edge-randimg drops-randimg; do rm -f $V/$t; JULIA_SITE_VERIFY=$V/$t LABEL=verify bash $H/random.sh $t > $V/$t.out 2>&1; sum $t; grep -a "^SUM" $V/$t.out | cut -c1-200; done
rm -f $V/cycle; JULIA_SITE_VERIFY=$V/cycle LABEL=verify bash $H/cyc.sh 100 > $V/cycle.out 2>&1; sum cycle; grep -a "^SUM" $V/cycle.out
upstream; for f in "" --compile-by-facts=all; do n=programs${f:+-all}; rm -f $V/$n; export JULIA_SITE_VERIFY=$V/$n JULIA_LOAD_PATH="@:$I/mixed:@stdlib"
  for s in "$I/big/tails.jl" "$I/mixed/boxed.jl small" "$I/mixed/boxed.jl real" "$I/mixed/solve.jl"; do $J -t1 $f --project=$UP $s > $V/$n.out 2>&1 & done; wait; unset JULIA_SITE_VERIFY; sum $n; done; } > $H/logs/verify.log 2>&1; cat $H/logs/verify.log
