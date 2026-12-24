#!/bin/bash
# chk1-review: a file of cases on the stage and before it, in shards; logs/<file>-<label>-<library>.tsv.
#     [LIBS="chk1-snap chk1-base"] [N=12] tools-local/onnode.sh -c 24 -m 90G -t 1:00:00 -- bash wt/chk1r-exp/implementation/chk1-review/run.sh <cases.jl> <label> [regex]
set -e; H=$(cd "$(dirname "$0")" && pwd); cd "$H"; f=$1; l=$2; rx=${3:-}; N=${N:-12}
for L in ${LIBS:-chk1-snap chk1-base}; do ( export LIB=$L; source ./common.sh; set +e; o=logs/$(basename $f .jl)-$l-$(basename $L).tsv
  { header; $J --project=$LIB -e 'using TraitWorld' 2>&1 | tail -3; } > $o.head; T=$(mktemp -d $W/chk1r-work/sh.XXXX)
  for i in $(seq 1 $N); do ( timeout ${TL:-3000} $J --project=$LIB harness.jl $f $i/$N "$rx" > $T/$i 2> $T/$i.err; e=$?; [ $e = 0 ] || { echo "SHARD $i exit $e"; tail -3 $T/$i.err | cut -c1-300; } >> $T/$i ) & done; wait
  { cat $o.head; cat $(seq -f "$T/%g" 1 $N); } > $o; rm -rf $o.head $T
  awk -F'\t' -v n=$(basename $o) 'NF>4{k[$4]++} END{printf "%s:", n; for(x in k) printf " %s %d;", x, k[x]; print ""}' $o ) & done; wait
