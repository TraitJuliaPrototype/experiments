#!/bin/bash
# orders.jl, each set and mode in a session of its own.   onnode.sh -c 8 -m 60G -t 1:00:00 -- env ARMS="stage" bash <this> <label> [orders] [entries at most]
source "$(dirname "$0")/common.sh"; l=$1; shift; o=$W/orders-$l; mkdir -p $o
for a in ${ARMS:-base stage}; do for s in ${SETS:-ports comp}; do for m in ${MODES:-session check}; do ( tree $a; pk $s; ${LIMITS:+export LIMITS=$o/limits-$a-$s-$m}; $J --project=$P ${PATCH:+-L $PATCH} $H/orders.jl $s $m ${@:-8} > $o/$a-$s-$m 2>&1 ) & done; done; done; wait
{ header; for a in ${ARMS:-base stage}; do for s in ${SETS:-ports comp}; do for m in ${MODES:-session check}; do echo "== $a $s $m"; grep -v "^WARN\|^  Julia 1.12\|^  !!!\|^Hint\|^To make" $o/$a-$s-$m | cut -c1-900; done; done; done; } > $H/logs/orders-$l.log; grep "^==\|^ENT\|^TOTAL\|^ORDER 0\|^ALONE\|^ERROR" $H/logs/orders-$l.log
