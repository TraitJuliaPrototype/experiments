#!/bin/bash
# tentative.jl on both trees.   onnode.sh -c 4 -m 40G -t 40:00 -- bash <this>
source "$(dirname "$0")/common.sh"; o=$W/tentative; rm -rf $o; mkdir -p $o
for t in base stage; do ( tree $t; $J --project=$R/TraitWorld $H/tentative.jl ${N:-400} > $o/$t 2> $o/$t.err || tail -5 $o/$t.err >> $o/$t ) & done; wait
{ header; for t in base stage; do echo "== $t"; cut -c1-300 $o/$t; done; } > $H/logs/tentative.log
