#!/bin/bash
# V1 alone (the review of ne6): the row's process with its peak memory and time, the bounds engine (SETTING=on) and the
# present check (SETTING=off), after the same module in plain Julia with no check (the control: what Julia itself takes
# on a 300-deep type). Peak memory: Julia's Sys.maxrss at exit.
#     tools-local/onnode.sh -c 4 -t 1:30:00 -m 60G -- bash wt/ne6r-exp/implementation/ne6-review/v1_alone.sh <label>
source "$(dirname "$0")/common.sh"
label=$1; out=$H/logs/v1-$label.log
D=$(python3 -c "print('Vector{'*300 + 'X' + '}'*300)")
MX='atexit(() -> println("maxrss ", Sys.maxrss() >> 20, " MB"))'
{ header
  echo "=== plain Julia, no check"
  s=$(date +%s); timeout 1200 $J -e "$MX; module P; const D300{X} = $D; v1(x::D300{T}) where {T} = x isa D300{Int} ? \"an int\" : 1; end; t = @elapsed r = P.v1(P.D300{Int}()); println(\"plain v1: \", repr(r), \" in \", round(t; digits = 2), \" s\")" 2>&1 | tail -3
  echo "exit ${PIPESTATUS[0]}, $(( $(date +%s) - s )) s"
  for set in on off; do
    echo "=== row V1 alone, setting $set"
    export SETTING=$set; source $H/common.sh
    s=$(date +%s); timeout 2400 $J --project=$LIB -e "$MX; popfirst!(ARGS); include(\"$H/../ne6/corpus.jl\")" -- x -v $H/rows/v1_deep300_isa.jl 2>&1 | filt | grep -v '^\s*$' | cut -c1-300 | tail -6
    echo "exit ${PIPESTATUS[0]}, $(( $(date +%s) - s )) s"
  done
} > $out 2>&1
cat $out
