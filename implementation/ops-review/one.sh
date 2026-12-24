#!/bin/bash
# one program, its log in logs/<program>-<label>.log (KEEP='regex': only these lines).   [JT= LIB= SETTING= PROJ= JFLAGS=] onnode.sh -c 4 -m 20G -t 30:00 -- bash <this> <program.jl> <label> [args…]
source "$(dirname "$0")/common.sh"; f=$1 l=$2; shift 2; cd $H; o=$LOGS/$(basename $f .jl)-$l.log
{ header; timeout ${TL:-1500} $J --project=${PROJ:-$LIB} $f "$@"; echo "exit $?"; } 2>&1 | grep -vE "world prior|^┌ Warning: the method |^└ @ TraitWorld .*declared.jl|semantics for global|may malfunction|will error in future|^Hint: Add an app|To make this warning" | { [ -n "${KEEP:-}" ] && grep -E "^node|^exit|ERROR|$KEEP" || cat; } > $o; tail -n ${TAIL:-40} $o | cut -c1-${CUT:-260}
