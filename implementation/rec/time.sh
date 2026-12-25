#!/bin/bash
# criterion (d): the inference's time over the ports' instances (orders.jl, one order after the instances' own), the arms one after another, alternating.   onnode.sh -c 2 -m 20G -t 40:00 -- bash <this> [rounds]
source "$(dirname "$0")/common.sh"; export ALONE=1; o=$W/time; mkdir -p $o; rm -f $o/*
for i in $(seq ${1:-3}); do for a in base stage; do tree $a; pk ports; for m in session check; do $J --project=$P $H/orders.jl ports $m 1 2000 > $o/$m-$a-$i 2>&1; done; done; done
{ header; for m in session check; do for a in base stage; do for i in $(seq ${1:-3}); do grep "^ORDER\|^ALONE\|^ERROR" $o/$m-$a-$i | sed "s/^/$m $a $i: /"; done; done; done; } > $H/logs/time.log; cat $H/logs/time.log
