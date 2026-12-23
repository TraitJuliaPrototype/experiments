#!/bin/bash
# arch2: one program with the library, the engine on (SETTING=off: off), its log in logs/.
#     tools-local/onnode.sh -c 4 -m 24G -t 40:00 -- bash wt/arch2-exp/implementation/arch2/one.sh <program.jl> <label> [args…]
export SETTING=${SETTING:-on}; source "$(dirname "$0")/common.sh"; f=$1 label=$2; shift 2; cd $AH
{ header; echo "sources $(git -C $AH rev-parse --short HEAD)$(git -C $AH diff --quiet HEAD -- . ':!logs' || echo '+dirty')"
  timeout ${TL:-2000} $J --project=${ENVP:-$LIB} $f "$@"; echo "exit $?"; } 2>&1 > logs/$(basename $f .jl)-$label.log 2>&1; tail -n ${TAIL:-5} logs/$(basename $f .jl)-$label.log | cut -c1-300
