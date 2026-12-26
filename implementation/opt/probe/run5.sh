#!/bin/bash
# memory.jl on plain Julia and on the build, one after the other: logs/memory-*.log     tools-local/onnode.sh -c 4 -m 24G -t 20:00 -- <this>
source "$(dirname "$0")/common.sh"
for b in plain build; do [ $b = plain ] && X=$R/julia-vanilla || X=$JT; { header; echo "run on $X"; taskset -c $(taskset -cp $$ | sed 's/.*: //;s/[,-].*//') $X/julia --startup-file=no $D/memory.jl; } > $L/memory-$b.log 2>&1; done
