#!/bin/bash
# TREE=... images.sh <first> <last>
source "$(dirname "$0")/env.inc"; cd $H; o=logs/images$TAG-$1-$2-$ARM.log; header > $o; T=$(mktemp -d -p $R/wt/t561r-depot); $J -e 'using TraitWorld'
one() { D=$1/$2; mkdir -p $D; export JULIA_DEPOT_PATH=$D/depot:$JULIA_DEPOT_PATH JULIA_LOAD_PATH="@:$D/pkgs:@stdlib"
  $J images.jl write $D/pkgs $2 > $D/w 2>&1 || head -c 600 $D/w; timeout 1200 $J -e 'using ImT; using ImU' > $D/pre 2>&1 || { echo "seed $2 build WRONG $(grep -am1 -E 'ERROR|signal' $D/pre | cut -c1-300)"; }
  for m in cold warm; do timeout -k 5 1200 $J $L images.jl run $2 $m > $D/$m 2> $D/$m.e; e=$?; cat $D/$m; [ $e = 0 ] || echo "seed $2 $m exit $e WRONG $(grep -am1 -oE 'signal [0-9]+|ERROR.*|Unreachable.*' $D/$m.e | cut -c1-300)"; done; rm -rf $D; }
export L; export -f one; echo ${SEEDS:-$(seq $1 $2)} | tr " " "\n" | xargs -P ${PAR:-14} -I{} bash -c "one $T {}" >> $o; rm -rf $T
echo "TOTAL wrong lines $(grep -c WRONG $o); $(awk '/^seeds/ {a+=$5; w+=$8; t+=$12; k+=$15} END {print "asked", a, "wrong", w, "image code", t, "kept", k}' $o)" >> $o; cut -c1-900 $o | tail -${N:-14}
