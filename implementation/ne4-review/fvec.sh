#!/bin/bash
# fvec.jl (question 4), the engine compiled in: fvec.sh <label>
source "$(dirname "$0")/common.sh"
{ header; timeout 1200 nice -n 10 $J --project=$H/env-odecore $H/fvec.jl; echo "exit $?"; } 2>&1 | filt > $H/logs/fvec-$1.log
