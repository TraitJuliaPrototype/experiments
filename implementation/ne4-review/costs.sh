#!/bin/bash
# costs.jl (questions 4 and 6), the engine compiled in: costs.sh <label>
source "$(dirname "$0")/common.sh"
label=$1
{ header; timeout 2400 nice -n 10 $J --project=$H/env-odecore $H/costs.jl; echo "exit $?"; } 2>&1 | filt > $H/logs/costs-$label.log
