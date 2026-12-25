#!/bin/bash
# the last steps of ../comp/run.sh (what builds ahead, trimmed builds, later packages, first result, loops), side by side; `builds ahead` takes 20 minutes on every build.
#   tools-local/onnode.sh -c 24 -m 160G -t 2:00:00 -- env LIB=… JT=… LOGS=… WORK=… DB=… bash <this>
source "$(dirname "$0")/../comp/common.sh"
(ARMS=typed bash $H/arms.sh $H/ahead.jl > $LOGS/ahead.log 2>&1) &
(bash $H/trim.sh; PROG=$H/plain/closed.jl bash $H/trim.sh; bash $H/late.sh; bash $H/ttfx.sh; ARMS="typed plain vanilla" JOBS=1 bash $H/arms.sh $H/loops.jl 2>&1 | grep "^==\|^LOOP\|^ERROR" | tee $LOGS/loops.log) &
wait
