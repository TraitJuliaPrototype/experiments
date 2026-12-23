#!/bin/bash
# chk1: one program with the library, the engine on (SETTING=off: off), its log in logs/<program>-<label>-<library>.log.
#     [LIB=wt/chk1-base] tools-local/onnode.sh -c 4 -m 24G -t 40:00 -- bash wt/chk1-exp/implementation/chk1/one.sh <program.jl> <label> [args…]
export SETTING=${SETTING:-on}; source "$(dirname "$0")/common.sh"; f=$1 label=$2; shift 2; cd $AH
o=logs/$(basename $f .jl)-$label-$(basename $LIB).log
{ header; echo "sources $(git -C $AH rev-parse --short HEAD)$(git -C $AH diff --quiet HEAD -- . ':!logs' || echo '+dirty')"
  timeout ${TL:-2000} $J --project=${ENVP:-$LIB} $f "$@"; echo "exit $?"; } > $o 2>&1; sed -i "/^WARNING: Detected\|^  Julia 1.12 has\|^  !!! This\|^Hint: Add an app\|^To make this warn/d" $o; tail -n ${TAIL:-5} $o | cut -c1-${CUT:-300}
