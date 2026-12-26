#!/bin/bash
# probes.sh <program.jl>...: programs built with the trial, one MEM after another (MODES), each binary against its session
#   tools-local/onnode.sh -c 8 -- env MODES="base pre" bash <here>/probes.sh <programs>
source "$(dirname "$0")/env.sh"; MODES=${MODES:-base pre}; head_of
$J --startup-file=no --project=$TWP -e 'using TraitWorld'
for m in $MODES; do echo "##### MEM=$m"; mode_of $m; $J --startup-file=no --project=$TWP $H/trim.jl "$@" 2>&1; done
