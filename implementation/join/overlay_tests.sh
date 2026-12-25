#!/bin/bash
# Julia's own tests of method tables laid over and of invalidation, on `next` and this stage: logs/overlay-tests-<stage>.log      tools-local/onnode.sh -c 8 -m 40G -t 1:00:00 -- bash <this>
for STAGE in next join; do ( export STAGE; source "$(dirname "$0")/common.sh"; cd $JT/test; { header; $JT/julia --startup-file=no runtests.jl Compiler/AbstractInterpreter Compiler/invalidation Compiler/special_loading; echo "exit $?"; } 2>&1 | tail -60 > $AH/logs/overlay-tests-$STAGE.log ) & done; wait
