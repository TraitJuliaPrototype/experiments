#!/bin/bash
# The review's probes (../ne-review/probes.jl) on ne4: the bounds engine compiled in (SETTING=on).
#     tools-local/onnode.sh -c 4 -t 0:40:00 -m 16G -- bash wt/ne4-exp/implementation/ne4/probes.sh <label> [ids...]
source "$(dirname "$0")/common.sh"
label=$1; shift
{ header; timeout 2000 nice -n 10 $J --project=$LIB $H/../ne-review/probes.jl "$@"; echo "exit $?"; } 2>&1 | filt | tee $H/logs/probes-$label.log
