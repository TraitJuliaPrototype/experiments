#!/bin/bash
# min.jl's cases with the library loaded (its hook decides), and memberships.jl.   tools-local/onnode.sh -c 16 -m 60G -t 40:00 -- bash <this>
set -e; source "$(dirname "$0")/common.sh"; arm typed; OUT=${OUT:-lib}; o=$WORK/$OUT; rm -rf $o; mkdir -p $o
$J --project=$PROJ -e "using Uncertain, RingBuffers, SortedMaps, Numerics, TextTables" > $o/pre 2>&1
n=100; for c in "f2 plain caller" "f3 itself" "sum of sums, plain caller" "three sums itself" "recursion by sum itself" "recursion itself"; do n=$((n+1)); $J --project=$PROJ -e 'using TraitWorld; include(popfirst!(ARGS))' $D/min.jl "$c" > $o/$n 2>&1 & done
for c in pre prefit+pre abs2; do n=$((n+1)); $J --project=$PROJ $D/memberships.jl $c > $o/$n 2>&1 & done; wait
{ header; cat $o/[0-9]*; } > $LOGS/$OUT.log
