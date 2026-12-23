#!/bin/bash
# m510 (E-882): images.jl, a process per order, the images written first.   TREE=<tree> images.sh
source "$(dirname "$0")/common.sh"; cd $H; o=$H/logs/images-$L.log; header > $o; export JULIA_LOAD_PATH="@:$H/pkgs:@stdlib"
$J -e 'using TraitWorld, FTypes, FUse, FFam, FElt, FBoth, FUseFam, FUseBoth, FLow, FJoin, FLowJoin' > /dev/null 2>&1 || echo 'images not written  WRONG' >> $o; t=$(tmpd)
while read -r k; do
  timeout 300 $J images.jl $k > $t/o 2> $t/e; e=$?; cat $t/o >> $o
  [ $e = 0 ] || echo "$k  CRASH $(grep -am1 -oE 'signal [0-9]+|ERROR.*' $t/e) exit $e  WRONG" >> $o
done <<'K'
FUse fam elt
FUse elt fam
FUse FFam FElt
FUse FElt FFam
FUse FBoth
FFam FUse FElt
FElt FUse FFam
FFam FElt FUse
FBoth FUse
FUseFam FElt
FUseFam elt
FUse FUseFam FElt
FUseBoth
FUse FUseBoth
FUse FFam elt
FUse fam FElt
FUse FLowJoin
FLowJoin FUse
FUse FLow FJoin FElt
FUse FLow FElt FJoin
FUse FJoin FElt FLow
FElt FUse FLow FJoin
FJoin FUse FElt FLow
FLow FUse FElt FJoin
K
echo "orders right $(grep -c 'right$' $o), wrong $(grep -cE '^F.*WRONG$' $o)" >> $o; tail -1 $o
