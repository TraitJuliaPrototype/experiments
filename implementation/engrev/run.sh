#!/bin/bash
# one Julia process per shard:   [ENGINE=off] onnode.sh -c N … -- bash run.sh <script> <label> <shards> <first> <n per shard>
source "$(dirname "$0")/common.sh"; s=$1 l=$2 k=$3 f=$4 n=$5; mkdir -p $AH/logs/$l; header > $AH/logs/$l/head
for i in $(seq 0 $((k-1))); do (ulimit -v 14000000; timeout ${TO:-3000} $J --project=$LIB -t 1 $AH/$s $((f+i*n)) $n > $AH/logs/$l/$i.tsv 2> $AH/logs/$l/$i.err; tail -c 400 $AH/logs/$l/$i.err > $AH/logs/$l/$i.tail; rm $AH/logs/$l/$i.err) & done; wait
