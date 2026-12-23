#!/bin/bash
# m510-review: one program, its output kept as logs/<program>-<label>.log.   TREE=<tree> [T=threads] run1.sh <program> [arg ...]
source "$(dirname "$0")/common.sh"; cd $H; o=$H/logs/$(basename $1 .jl)${2:+-$2}-$L.log; header > $o
timeout -k 5 ${TL:-900} $J ${T:+-t$T} "$@" >> $o 2>&1; echo "exit $?" >> $o; cut -c1-300 $o | tail -${N:-60}
