#!/bin/bash
# m424 (E-792): images.jl, a process each, the images written first.   images.sh <label>   (JT=<julia tree>)
source "$(dirname "$0")/common.sh"; o=$H/logs/images-$1.log; header > $o; cd $H
export JULIA_LOAD_PATH="@:$H/pkgs:@stdlib"
$J -e 'using TraitWorld, Am424, Bm424, Dm424; println("cached images: ", all(m -> Base.pkgorigins[Base.PkgId(m)].cachepath !== nothing, (Am424, Bm424, Dm424)))' >> $o 2>&1
for k in none session before after ended; do timeout 200 $J images.jl $k > /tmp/m424i.$$ 2> /tmp/m424i.$$.err; e=$?; [ $e = 0 ] && grep -a '|' /tmp/m424i.$$ >> $o || echo "$(grep -am1 '|' /tmp/m424i.$$) CRASH $(grep -am1 -oE 'Unreachable reached|signal [0-9]+|ERROR.*' /tmp/m424i.$$.err) exit $e  WRONG" >> $o; done
rm -f /tmp/m424i.$$*; cat $o
