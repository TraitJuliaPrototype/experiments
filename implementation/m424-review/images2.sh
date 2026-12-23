#!/bin/bash
# m424-review (E-824): prog/images2.jl, a process each, the images written first.   images2.sh <label>   (JT=<julia tree>)
source "$(dirname "$0")/common.sh"; o=$H/logs/images2-$1.log; header > $o; cd $H/prog; export JULIA_LOAD_PATH="@:$H/pkgs:@stdlib"
$J -e 'using TraitWorld, SSet, SMem, SUse, SJoin, SUseJ' >> $o 2>&1; t=$(mktemp -d)
for k in before after session joined; do for f in boxed nospec typ pair several; do
  timeout 200 $J images2.jl $k $f > $t/o 2> $t/e; e=$?; [ $e = 0 ] && cat $t/o >> $o || echo "$(head -1 $t/o)  CRASH $(grep -am1 -oE 'Unreachable reached|signal [0-9]+|ERROR.*' $t/e) exit $e  WRONG" >> $o; done; done; rm -rf $t; cat $o
