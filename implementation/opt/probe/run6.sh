#!/bin/bash
# invalid.jl on plain Julia and on the build: logs/invalid.log      tools-local/onnode.sh -c 2 -m 8G -t 10:00 -- <this>
source "$(dirname "$0")/common.sh"; { header; for X in $R/julia-vanilla $JT; do $X/julia --startup-file=no $D/invalid.jl; done; } > $L/invalid.log 2>&1
