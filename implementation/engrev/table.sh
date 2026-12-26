#!/bin/bash
# [ENGINE=off] [VARIANT=noread] table.sh <shards>
source "$(dirname "$0")/common.sh"; k=$1; o=$AH/logs/table-$ENGINE${VARIANT:+-$VARIANT}; mkdir -p $o; header > $o/head
for i in $(seq 0 $((k-1))); do $J --project=$LIB -t 1 $AH/table.jl $i $k > $o/$i.tsv 2> $o/$i.err & done; wait
