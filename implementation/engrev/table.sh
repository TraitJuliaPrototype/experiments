#!/bin/bash
source "$(dirname "$0")/common.sh"; k=$1; mkdir -p $AH/logs/table-$ENGINE; header > $AH/logs/table-$ENGINE/head
for i in $(seq 0 $((k-1))); do $J --project=$LIB -t 1 $AH/table.jl $i $k > $AH/logs/table-$ENGINE/$i.tsv 2> $AH/logs/table-$ENGINE/$i.err & done; wait
