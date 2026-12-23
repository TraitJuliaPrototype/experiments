#!/bin/bash
# chk1: gates by name, as the oracles run them (the engine off in the process, a gate turns it on): gates.sh <label> <gate…>
export SETTING=off; source "$(dirname "$0")/common.sh"; l=$1; shift
{ header; for g in "$@"; do s=$(date +%s); timeout 1500 $J --project=$LIB $AH/../gates/$g*.jl 2>&1; echo "exit $? after $(( $(date +%s) - s )) s"; done; } > $AH/logs/gates-$l-$(basename $LIB).log
tail -n ${TAIL:-40} $AH/logs/gates-$l-$(basename $LIB).log | cut -c1-600
