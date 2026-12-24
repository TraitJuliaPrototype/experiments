#!/bin/bash
# comp (e): the program's time to first result in fresh sessions, the arms by turns.   tools-local/onnode.sh -c 2 -m 20G -t 30:00 -- bash <this>
source "$(dirname "$0")/common.sh"; python3 $H/setup.py $WORK $LIB
for a in typed plain vanilla; do ( arm $a; $J --project=$PROJ -e "using Lab" ) > /dev/null 2>&1; done
{ header; for i in $(seq ${RUNS:-5}); do for a in typed typed-quiet plain vanilla; do ( n=$a; [ $a = typed-quiet ] && { export QUIET=1; a=typed; }; arm $a; echo "$n	$($J --project=$PROJ $H/ttfx.jl 2>/dev/null | grep TTFX)" ); done; done; } | tee $LOGS/ttfx.log
