#!/bin/bash
# ne9-review: one program with a library: LIB=… tools-local/onnode.sh -c 2 -m 12G -t 20:00 -- bash …/one.sh <program.jl> <label> [args…]
source "$(dirname "$0")/common.sh"; f=$1 label=$2; shift 2
{ header; timeout 1000 $J --project=$LIB $RH/$f "$@"; echo "exit $?"; } 2>&1 | tee $RH/logs/$(basename $f .jl)-$label-$(basename $LIB).log
