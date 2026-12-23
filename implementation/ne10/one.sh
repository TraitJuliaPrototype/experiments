#!/bin/bash
# ne10: one program with a library, its log in logs/.
#     [LIB=TraitWorld] tools-local/onnode.sh -c 4 -m 16G -t 20:00 -- bash wt/ne10-exp/implementation/ne10/one.sh <program.jl> <label> [args…]
source "$(dirname "$0")/common.sh"; f=$1 label=$2; shift 2; cd $NH; ulimit -c 0
{ header; timeout ${TL:-1100} $J --project=$LIB $f "$@"; echo "exit $?"; } 2>&1 | tee $NH/logs/$(basename $f .jl)-$label-$(basename $LIB).log
