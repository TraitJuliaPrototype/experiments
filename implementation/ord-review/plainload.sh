#!/bin/bash
# plainload.jl on the three trees: dumps once, then the time in 7 rounds, arms in turn.   onnode.sh -c 3 -m 30G -t 60:00 -- bash <this>
source "$(dirname "$0")/common.sh"; o=$W/dump; P="Random Dates LinearAlgebra Statistics SparseArrays TOML Test Printf Pkg REPL"; one() { tree $1; $J --compiled-modules=no $H/plainload.jl $2 $P 2>&1 | grep -v "^WARN\|^┌\|^│\|^└" | tail -3; }
{ header; for t in base stage vanilla; do echo "dump $t: $(one $t $o/plain-$t)"; done; for i in 1 2 3 4 5 6 7; do for t in stage base vanilla; do echo "$i $t: $(one $t -)"; done; done; } > $H/logs/plainload.log 2>&1
