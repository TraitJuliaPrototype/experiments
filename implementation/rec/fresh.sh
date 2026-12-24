#!/bin/bash
# fresh.jl and the inference's time over the ports, the arms one after another, alternating.   onnode.sh -c 2 -m 20G -t 40:00 -- bash <this> [entries] [rounds]
source "$(dirname "$0")/common.sh"; export ALONE=1; o=$W/fresh; mkdir -p $o; rm -f $o/*
for i in $(seq ${2:-3}); do for a in base stage; do tree $a; pk ports; $J --project=$P $H/fresh.jl ${1:-60} > $o/fresh-$a-$i 2>&1; $J --project=$P $H/orders.jl ports session 1 2000 > $o/session-$a-$i 2>&1; $J --project=$P $H/orders.jl ports check 1 2000 > $o/check-$a-$i 2>&1; done; done
{ header; for a in base stage; do for i in $(seq ${2:-3}); do for k in fresh session check; do grep "^ROUND\|^ORDER\|^ALONE\|^ERROR" $o/$k-$a-$i | sed "s/^/$a $i $k: /"; done; done; done; } > $H/logs/time.log; cat $H/logs/time.log
