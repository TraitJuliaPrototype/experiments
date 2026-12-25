#!/bin/bash
# one program on one tree, into logs/<program>-<tree>.log.   A=base|stage tools-local/onnode.sh -c 4 -- run1.sh <program>.jl [arg ...]
source "$(dirname "$0")/common.sh"; cd $H; p=$1; shift; L=$H/logs/$(basename $p .jl)-$A${LABEL:+-$LABEL}.log
{ header; $J $p "$@"; echo "exit $?"; } > $L 2>&1; cut -c1-${COLS:-300} $L | head -${N:-200}
