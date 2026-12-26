#!/bin/bash
# random programs of definitions, memberships and calls (late.jl), in a session and over package images loaded in six orders, in the product setting and under `all`.
#   A=<arm> tools-local/onnode.sh -c 24 -m 100G -t 2:00:00 -- bash <this> [session seeds] [image seeds] [first seed]        logs/late-<A><-LABEL>.log
source "$(dirname "$0")/common.sh"; n=${1:-300}; m=${2:-60}; f=${3:-1}; L=$H/logs/late-$A${LABEL:+-$LABEL}.log; export PKD=$(mktemp -d -p $TMPDIR late-XXXX) J H I A LIB; P=${SLURM_CPUS_PER_TASK:-4}; J="$J --project=$LIB"
for t in "" --compile-by-facts=all; do $J $t -e 'using TraitWorld' > /dev/null 2>&1; done
sess() { t=${2:+all}; timeout -k 5 1800 $J $2 $H/late.jl session $1 $(($1 + 4)) > $PKD/s$1.${t:-product} 2>&1 || echo "CRASH session $1" >> $PKD/s$1.${t:-product}; }
img() { s=$1; [ -e $PKD/prog-$s ] || $J $H/late.jl gen $PKD $s > $PKD/$s.gen 2>&1; for t in product all; do F=; [ $t = all ] && F=--compile-by-facts=all; export JULIA_LOAD_PATH="@:$PKD:@stdlib"
  $J $F -e "using Lt${s}A" > $PKD/$s.pre.$t 2>&1; for p in M N S T; do $J $F -e "using Lt${s}$p" >> $PKD/$s.pre.$t 2>&1; done
  for o in A,M,S,N,T A,S,M,T,N A,N,T,M,S A,M,N,S,T A,T,M,N,S A,T,N,S,M; do timeout -k 5 900 $J $F $H/late.jl image $s $o 2> /dev/null >> $PKD/i$s.$t || echo "CRASH image $s $o" >> $PKD/i$s.$t; done; done; }
export -f sess img; { for s in $(seq $f 5 $((f + n - 1))); do echo "sess $s"; echo "sess $s --compile-by-facts=all"; done; [ $m -gt 0 ] && for s in $(seq $f $((f + m - 1))); do echo "img $s"; done; } | xargs -P $P -I{} bash -c "{}"
{ header; echo "session seeds $f to $((f + n - 1)), image seeds $m"; for t in product all; do for w in s i; do cat $PKD/$w*.$t 2>/dev/null | grep -a "^SEED" | awk -v t=$t -v w=$w '{a += $5; s += $7; r += ($7 > 0); l += ($9 > 0); q += $9; n++} END {printf "SUM %s, %s: programs %d, stale %d; asked %d; not stale but wrong by the lookup itself (968): %d in %d programs\n", t, w == "s" ? "session" : "images", n, r, a, q, l}'; done; done
  grep -ah "CRASH\|signal\|^ERROR" $PKD/*.product $PKD/*.all $PKD/*.gen | sort | uniq -c | head -20; cat $PKD/*.product $PKD/*.all | grep -a -A3 "^STALE" | cut -c1-900 | head -${SHOW:-200}; } > $L; grep "SUM\|CRASH" $L; echo $PKD
