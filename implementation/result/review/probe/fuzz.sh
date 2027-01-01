#!/bin/bash
# fuzz.jl on N seeds side by side     A=result N=12 tools-local/onnode.sh -c 12 -m 60G -t 40:00 -- bash <this> [programs]
source "$(dirname "$0")/common.sh"; X=$(mktemp -d); { header; for s in $(seq ${N:-12}); do $J --project=$ROOT/TraitWorld $D/fuzz.jl $s ${1:-120} > $X/$s 2>&1 < /dev/null & done; wait; for s in $(seq ${N:-12}); do cat $X/$s; done; } > $L/fuzz-$A.log; rm -rf $X; grep "^seed\|OUTSIDE\|^ERROR" $L/fuzz-$A.log | head -40
