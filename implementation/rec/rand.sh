#!/bin/bash
# ord-review's random programs (rand.jl: each program's types and values, inferred from each of its functions first) on the trees.   onnode.sh -c 16 -m 60G -t 1:00:00 -- bash <this> <seeds per job> <jobs per arm>
source "$(dirname "$0")/common.sh"; S=${1:-60}; N=${2:-8}; o=$W/rand; rm -rf $o; mkdir -p $o; X="base.mixed stage.mixed base.twin stage.twin vanilla.twin"
for a in $X; do tree ${a%.*}; for i in $(seq 0 $((N - 1))); do ( timeout -k 5 ${TL:-600} $J $H/../ord-review/rand.jl $((i * S + 1)) $(((i + 1) * S)) ${a#*.} > $o/$a-$i 2> /dev/null || echo "EXIT $? $a-$i" >> $o/$a-$i ) & while [ $(jobs -r | wc -l) -ge ${JOBS:-16} ]; do wait -n; done; done; done; wait
{ header; echo "seeds 1 to $((S * N)) an arm"; cd $o; bash $H/../ord-review/randsum.sh; } > $H/logs/rand.log; cat $H/logs/rand.log
