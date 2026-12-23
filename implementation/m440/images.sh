#!/bin/bash
# m440 (E-858): images.jl, a process each, the images written first.   images.sh <label>   (JT=<julia tree>)
source "$(dirname "$0")/common.sh"; o=$H/logs/images-$1.log; header > $o; cd $H; export JULIA_LOAD_PATH="@:$H/pkgs:@stdlib"
$J -e 'using TraitWorld, NTypes, NUse, NMem, NUseMem' >> $o 2>&1; t=$(mktemp -d)
for k in session after before written both; do
  timeout 200 $J images.jl $k > $t/o 2> $t/e; e=$?; cat $t/o >> $o; [ $e -le 1 ] && ! grep -q '^ERROR' $t/e || echo "$k  CRASH $(grep -am1 -oE 'Unreachable reached|signal [0-9]+|ERROR.*' $t/e) exit $e  WRONG" >> $o; done; rm -rf $t
echo "right $(grep -c 'right$' $o), wrong $(grep -c 'WRONG$' $o)" >> $o; cat $o
