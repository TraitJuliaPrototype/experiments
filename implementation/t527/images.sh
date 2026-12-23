#!/bin/bash
# t527 (E-913): images.jl, a process per order, the images written first.   TREE=wt/<tree> images.sh
source "$(dirname "$0")/common.sh"; cd $H; o=$H/logs/images-$L.log; header > $o; export JULIA_LOAD_PATH="@:$H/pkgs:@stdlib"
$J -e 'using TraitWorld, NTypes, NUse, NJoin, NUseJoined' >> $o 2>&1 || echo 'images not written  WRONG' >> $o
while read -r k; do timeout 300 $J images.jl $k >> $o 2>&1 || echo "$k  exit $?  WRONG" >> $o; done <<'K'
NUse decl
NUse NJoin
NJoin NUse
NUseJoined
NUse NUseJoined
NUseJoined NUse
K
echo "orders right $(grep -c 'right$' $o), wrong $(grep -c 'WRONG$' $o)" >> $o; cut -c1-300 $o
