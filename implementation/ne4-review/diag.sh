#!/bin/bash
# diag.jl on rows of rows/ (the engine compiled in): diag.sh <label> <row files...>
source "$(dirname "$0")/common.sh"
label=$1; shift
{ header; timeout 900 nice -n 10 $J --project=$LIB $H/diag.jl "$@"; echo "exit $?"; } 2>&1 | filt > $H/logs/diag-$label.log
