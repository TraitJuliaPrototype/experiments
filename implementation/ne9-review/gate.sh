#!/bin/bash
# ne9-review: gate n170 on a library: LIB=… tools-local/onnode.sh -c 2 -m 12G -t 10:00 -- bash …/gate.sh <label>
source "$(dirname "$0")/common.sh"
{ header; timeout 500 $J --project=$LIB $RH/../gates/n170_bounds_asks_noted.jl; echo "exit $?"; } 2>&1 | tee $RH/logs/n170-$1-$(basename $LIB).log
