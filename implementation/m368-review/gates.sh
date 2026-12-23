#!/bin/bash
# The gates of m368 and m424 (and any others named) on the builds named: gates.sh "<gate> ..." <build>...   Log: logs/gates.log
source "$(dirname "$0")/env.sh"; gs=$1; shift; L=$H/logs/gates${TAG:+-$TAG}.log; : > $L
for b in "$@"; do use $b; unset JULIA_LOAD_PATH; echo "# $(head_ $b)" >> $L
  for g in $gs; do f=$(ls $H/../gates/$g*.jl | head -1); p=$LIB; grep -q '^# project: TraitWorld' $f || p=$H/..
    ( timeout 400 nice $J -t2 --startup-file=no --project=$p $f > $DEP/out/g-$g.out 2>&1; rc=$?; echo "$(basename $f .jl) exit $rc: $(grep -m3 -E 'OK|Evaluated|ERROR|Expression' $DEP/out/g-$g.out | tr '\n' '|' | cut -c1-300)" > $DEP/out/g-$g.line ) & done; wait
  for g in $gs; do cat $DEP/out/g-$g.line >> $L; done; done; cat $L
