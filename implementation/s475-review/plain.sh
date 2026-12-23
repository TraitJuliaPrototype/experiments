#!/bin/bash
# from ../s475/plain.sh, on this directory's trees and depots
# plain types against vanilla v1.13.2 (the probe of E-852, ../m368-review/prog/plain.jl): no trait anywhere, the order, the
# subtyping, the intersections and the methods that warm and cold calls take; the lines that differ from vanilla's.
#     tools-local/onnode.sh -c 16 -m 60G -t 0:40:00 -- bash <this> <trials> <processes> <build>...
source "$(dirname "$0")/env.sh"; N=$1; K=$2; shift 2; L=$H/logs/plain.log; X=$R/wt/s475r-depot-plain; mkdir -p $X/out; echo "# plain types, $K processes of $N trials, $(date -Is) $(hostname)" > $L
for b in vanilla "$@"; do J=$(tree $b)/julia; export JULIA_DEPOT_PATH=$X: JULIA_LOAD_PATH=@stdlib
  for k in $(seq 0 $((K - 1))); do timeout 900 nice $J --startup-file=no $H/../m368-review/prog/plain.jl $((1 + k * N)) $N > $X/out/plain-$k.$b 2>&1 & done; wait
  for k in $(seq 0 $((K - 1))); do cat $X/out/plain-$k.$b; done > $X/out/plain.$b
  echo "$b $(git -C $(tree $b) log -1 --format=%h): lines $(wc -l < $X/out/plain.$b), pairs $(grep -c '^P' $X/out/plain.$b), functions $(grep -c '^D' $X/out/plain.$b), errors $(grep -c '^E' $X/out/plain.$b), differ from vanilla $(diff $X/out/plain.vanilla $X/out/plain.$b | grep -c '^>')" >> $L
  diff $X/out/plain.vanilla $X/out/plain.$b | head -10 | cut -c1-400 >> $L; done
