#!/bin/bash
# tools-local/onnode.sh -c 8 -m 40G -t 40:00 -- bash <this>
set -e; source "$(dirname "$0")/common.sh"; arm typed
$J --project=$PROJ -e "using Uncertain, RingBuffers, SortedMaps, Numerics, TextTables" > $LOGS/pre.log 2>&1
for c in ${*:-none types linefit}; do $J --project=$PROJ $D/why.jl $c > $LOGS/why-$c.log 2>&1 & done; wait
