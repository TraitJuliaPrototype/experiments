#!/bin/bash
# race.jl on both trees.   onnode.sh -c 4 -m 30G -t 30:00 -- bash <this> [rounds]
source "$(dirname "$0")/common.sh"; export JULIA_NUM_THREADS=4; for t in base stage; do tree $t; echo "== $t"; for i in 1 2; do timeout 600 $J $H/race.jl ${1:-2000} 2>&1 | cut -c1-600 | tail -8; done; done > $W/race.out; { header; cat $W/race.out; } > $H/logs/race.log; cat $H/logs/race.log
