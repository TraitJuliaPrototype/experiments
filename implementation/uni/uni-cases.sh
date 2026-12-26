#!/bin/bash
# cases.jl: logs/cases.log      tools-local/onnode.sh -c 2 -m 16G -t 20:00 -- <this>
source "$(dirname "$0")/common.sh"; { header; $J --project=$LIB $AH/cases.jl; } > $AH/logs/cases.log 2>&1
