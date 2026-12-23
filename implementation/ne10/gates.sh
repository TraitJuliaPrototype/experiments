#!/bin/bash
# ne10 (E-900): gates by name with a library, as the oracles run them (the engine off in the process, a gate turns it on): gates.sh <label> <gate…>
export SETTING=off; source "$(dirname "$0")/common.sh"; l=$1; shift
{ header; for g in "$@"; do s=$(date +%s); timeout 1500 $J --project=$LIB $NH/../gates/$g*.jl 2>&1; echo "exit $? after $(( $(date +%s) - s )) s"; done; } > $NH/logs/gates-$l-$(basename $LIB).log
