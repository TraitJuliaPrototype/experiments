#!/bin/bash
# prof.jl on TableCore and ODECore, one after the other. logs/prof-<label>.log     tools-local/onnode.sh -c 4 -m 60G -t 1:00:00 -- bash <this> <label>
source "$(dirname "$0")/common.sh"; o=$AH/logs/prof-$1.log
{ header; for m in TableCore ODECore; do $J --project=$WORK $AH/prof.jl $m 2>&1; done; echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } > $o; grep "^==\|^ERROR" $o
