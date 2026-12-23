#!/bin/bash
# m424-review (E-824): a plain application at run time, trees alternating on one node.   costab.sh <rounds> <tree> ...
source "$(dirname "$0")/common.sh"; o=$H/logs/costab.log; header > $o; n=$1; shift; cd $H/prog
for r in $(seq $n); do for t in "$@"; do echo "$t $($R/$t/julia --startup-file=no costab.jl)" >> $o; done; done; sort -s -k1,1 $o
