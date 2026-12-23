#!/bin/bash
# m440-review: the proposed gates.   TREE=<tree> gates.sh
source "$(dirname "$0")/common.sh"; cd $H; $J -e 'using TraitWorld'; (header; for g in ../gates/n21[567]_*.jl; do timeout 600 $J -t 1,1 $g 2>&1 | grep -v '^while'; done) > logs/gates-$L.log
