#!/bin/bash
#   A=open tools-local/onnode.sh -c 4 -m 20G -- bash <this>     -> logs/drawn.log
source "$(dirname "$0")/common.sh"; export COMP=$I/comp; { header; $J --depwarn=no --project=$WORK $H/drawn.jl 2>&1; x=$?; echo "exit $x"; } > $H/logs/drawn.log; tail -n 2 $H/logs/drawn.log
