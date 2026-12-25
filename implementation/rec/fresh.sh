#!/bin/bash
# fresh.jl, the arms by turns, nothing else in the job.   onnode.sh -c 2 -m 24G -t 1:00:00 -- bash <this> [entries] [orders] [rounds]
source "$(dirname "$0")/common.sh"; o=$W/fresh; mkdir -p $o; rm -f $o/*; N=${3:-3}
for i in $(seq $N); do for s in ${SETS:-ports comp}; do for a in ${ARMS:-base stage}; do ( tree $a; pk $s; $J --project=$P $H/fresh.jl $s ${1:-100} ${2:-1} > $o/$a-$s-$i 2>&1 ); done; done; done
{ header; for s in ${SETS:-ports comp}; do for a in ${ARMS:-base stage}; do for i in $(seq $N); do echo "== $a $s round $i"; grep -A2 "^EMPTY\|^KEPT\|^DIFFER\|^ERROR" $o/$a-$s-$i | cut -c1-700; done; done; done; } > $H/logs/fresh.log; cut -c1-330 $H/logs/fresh.log
