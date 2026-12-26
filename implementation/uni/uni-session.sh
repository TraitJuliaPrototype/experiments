#!/bin/bash
# session.jl: logs/session.log      tools-local/onnode.sh -c 2 -m 16G -t 20:00 -- <this>
source "$(dirname "$0")/common.sh"; { header; $J --project=$ROOT/work $AH/session.jl; } > $AH/logs/session.log 2>&1
