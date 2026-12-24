#!/bin/bash
# tools-local/onnode.sh -c 16 -m 40G -t 20:00 -- bash <this>       PATCH=<file>: a file loaded first (patched.jl)
set -e; source "$(dirname "$0")/common.sh"; OUT=${OUT:-min}; o=$WORK/$OUT; rm -rf $o; mkdir -p $o
cases=("f1 plain caller" "f2 plain caller" "f2 itself" "f2 itself first" "f3 itself" "f3 inner first" "f4 itself" "sum of sums, plain caller" "sum of sums itself" "three sums, plain caller" "three sums itself" "recursion by sum, plain caller" "recursion by sum itself" "recursion, plain caller" "recursion itself")
for T in ${TREES:-$JT $JV}; do n=100; for c in "${cases[@]}"; do n=$((n+1)); $T/julia --startup-file=no ${PATCH:+-L $PATCH} $D/min.jl "$c" > $o/$(basename $T)-$n 2>&1 & done; wait; done
{ header; for T in ${TREES:-$JT $JV}; do echo "== $T"; cat $o/$(basename $T)-*; done; } > $LOGS/$OUT.log
