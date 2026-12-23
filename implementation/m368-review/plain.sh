#!/bin/bash
# E-852: plain.jl on vanilla, next, m368 and the merge, <K> processes of <N> trials; the lines that differ from vanilla's.
source "$(dirname "$0")/env.sh"; N=$1; K=$2; shift 2; L=$H/logs/plain.log; echo "# plain types, $K processes of $N trials, $(date -Is) $(hostname)" > $L
for b in vanilla "$@"; do if [ $b = vanilla ]; then J=$R/julia-vanilla/julia; O=$R/wt/m368r-depot-m368/out; mkdir -p $O; export JULIA_DEPOT_PATH=$R/wt/m368r-depot-m368: JULIA_LOAD_PATH=@stdlib; h="vanilla $(git -C $R/julia-vanilla log -1 --format=%h)"; else use $b; O=$DEP/out; h=$(head_ $b); fi
  for k in $(seq 0 $((K - 1))); do timeout 900 nice $J --startup-file=no $H/prog/plain.jl $((1 + k * N)) $N > $O/plain-$k.$b 2>&1 & done; wait
  for k in $(seq 0 $((K - 1))); do cat $O/plain-$k.$b; done > $R/wt/m368r-depot-m368/out/plain.$b
  X=$R/wt/m368r-depot-m368/out; echo "$h: lines $(wc -l < $X/plain.$b), pairs $(grep -c '^P' $X/plain.$b), functions $(grep -c '^D' $X/plain.$b), errors $(grep -c '^E' $X/plain.$b), differ from vanilla $(diff $X/plain.vanilla $X/plain.$b | grep -c '^>')" >> $L
  diff $X/plain.vanilla $X/plain.$b | head -10 | cut -c1-400 >> $L; done; cat $L
