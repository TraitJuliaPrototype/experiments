#!/bin/bash
# fresh.jl, the arms side by side.   onnode.sh -c 4 -m 40G -t 1:00:00 -- bash <this> [entries] [orders]
source "$(dirname "$0")/common.sh"; o=$W/fresh; mkdir -p $o; rm -f $o/*
for a in ${ARMS:-base stage}; do for s in ports comp; do ( tree $a; pk $s; $J --project=$P $H/fresh.jl $s ${1:-100} ${2:-3} > $o/$a-$s 2>&1 ) & done; done; wait
{ header; for a in ${ARMS:-base stage}; do for s in ports comp; do echo "== $a $s"; grep -A2 "^EMPTY\|^KEPT\|^DIFFER\|^ERROR" $o/$a-$s | cut -c1-700; done; done; } > $H/logs/fresh.log; cut -c1-330 $H/logs/fresh.log
