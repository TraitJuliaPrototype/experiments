#!/bin/bash
# m510-review (E-895): images.jl, a process per order, the images written first.   TREE=<tree> images.sh
source "$(dirname "$0")/common.sh"; cd $H; o=$H/logs/images-$L.log; header > $o; export JULIA_LOAD_PATH="@:$H/pkgs:@stdlib"
$J -e 'using TraitWorld, FTypes, FUse, FFam, FElt, FBoth, FUseFam, FUseBoth, FLow, FJoin, FLowJoin, FOwn, FOwnR, FOwnQ, FOwnP, FOwnE, FUseOwn' > /dev/null 2>&1 || echo 'images not written  WRONG' >> $o; t=$(tmpd)
while read -r k; do
  timeout 300 $J images.jl $k > $t/o 2> $t/e; e=$?; cat $t/o >> $o
  [ $e = 0 ] || echo "$k  CRASH $(grep -am1 -oE 'signal [0-9]+|ERROR.*' $t/e) exit $e  WRONG" >> $o
done <<'K'
FUse FOwn
FOwn FUse
FUse fam FOwnR
FUse FOwnR fam
FFam FUse FOwnR
FOwnR FUse FFam
FUse FOwnQ elt
FUse FElt FOwnQ
FOwnQ FUse elt
FOwnQ FUse FOwnR
FUse FOwnR FOwnQ
FUse FOwnP elt
FUse FOwnP FElt
FUse FElt FOwnP
FUse elt FOwnP
FOwnP FUse FOwnR
FUseOwn elt
FUseOwn FElt
FUse FUseOwn FOwnR
FUse FOwnE
FOwnE FUse
K
echo "orders right $(grep -c 'right$' $o), wrong $(grep -cE '^F.*WRONG$' $o)" >> $o; tail -1 $o
