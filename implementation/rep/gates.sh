#!/bin/bash
# rep: gates by name, as the oracles run them: gates.sh <label> <gate…>   LIB=, SETTING=on for the engine
H0=$(cd "$(dirname "$0")" && pwd); W=$(cd "$H0/../../.." && pwd); export JT=$W/ops-julia2 LIB=$W/$(basename ${LIB:-rep-tw}) DB=${DB:-$W/rep-depot-gates} SETTING=${SETTING:-off}
source $H0/../ne8b/common.sh; l=$1; shift
{ header; for g in "$@"; do s=$(date +%s); timeout 1500 $J --project=$LIB $H0/../gates/$g*.jl 2>&1; echo "exit $? after $(( $(date +%s) - s )) s"; done; } > $H0/logs/gates-$l-$(basename $LIB)-$SETTING.log
tail -n ${TAIL:-40} $H0/logs/gates-$l-$(basename $LIB)-$SETTING.log | cut -c1-600
