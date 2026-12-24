#!/bin/bash
# one script on the three trees, no library: onnode.sh … -- bash one.sh <script> [args]   (log: logs/<script>.log)
source "$(dirname "$0")/common.sh"; s=$1; shift; o=$W/one-$s; rm -rf $o; mkdir -p $o
for t in ${TREES:-base stage vanilla}; do ( tree $t; $J $H/$s.jl "$@" > $o/$t 2>&1 ) & done; wait
{ header; for t in ${TREES:-base stage vanilla}; do echo "== $t"; cut -c1-300 $o/$t; done; } > $H/logs/$s.log; cat $H/logs/$s.log
