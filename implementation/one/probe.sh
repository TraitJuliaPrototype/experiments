#!/bin/bash
# A probe of point 3 or 4: logs/<name>.log     tools-local/onnode.sh -c 4 -t 0:30:00 -- <this> <name> [case…]
source "$(dirname "$0")/common.sh"; n=$1; shift
{ header; $J --project=$ROOT/work $AH/probes/$n.jl "$@"; } > $AH/logs/$n.log 2>&1
