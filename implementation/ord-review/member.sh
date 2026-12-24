#!/bin/bash
# member.jl in <n> orders on both trees.   onnode.sh -c 8 -m 40G -t 30:00 -- bash <this> [n]
source "$(dirname "$0")/common.sh"; o=$W/member; rm -rf $o; mkdir -p $o
for t in base stage; do ( tree $t; $J --project=$R/TraitWorld -e 'using TraitWorld'; for i in $(seq 1 ${1:-8}); do $J --project=$R/TraitWorld $H/member.jl $i > $o/$t-$i 2>&1 & while [ $(jobs -r | wc -l) -ge 4 ]; do wait -n; done; done; wait ) & done; wait
{ header; for t in base stage; do echo "== $t"; cat $(ls -v $o/$t-*) | cut -c1-500 | head -${L:-60}; done; } > $H/logs/member.log; cat $H/logs/member.log
