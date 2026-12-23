#!/bin/bash
# arch: one program with the library, the engine on, its log in logs/.
#     tools-local/onnode.sh -c 4 -m 24G -t 40:00 -- bash wt/arch-exp/implementation/arch/one.sh <program.jl> <label> [args…]
export SETTING=${SETTING:-on}; source "$(dirname "$0")/common.sh"; f=$1 label=$2; shift 2; cd $AH
{ header; timeout ${TL:-2000} $J --project=${ENVP:-$LIB} $f "$@"; echo "exit $?"; } 2>&1 | tee logs/$(basename $f .jl)-$label.log | tail -n ${TAIL:-5}
