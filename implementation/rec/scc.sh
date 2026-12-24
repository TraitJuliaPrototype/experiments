#!/bin/bash
# scc.jl on the stage.   onnode.sh -c 4 -m 30G -t 20:00 -- bash <this> [entries]
source "$(dirname "$0")/common.sh"; tree stage
for s in ports comp; do ( pk $s; $J --project=$P $H/scc.jl $s ${1:-200} > $H/logs/scc-$s.log 2>&1 ) & done; wait
