#!/bin/bash
# Julia's own tests of what the stage changed, on an arm.   A=<arm> tools-local/onnode.sh -c 8 -m 60G -t 2:00:00 -- bash <this> [test …]        logs/jltests-<A>.log
source "$(dirname "$0")/common.sh"; L=$H/logs/jltests-$A.log; export JULIA_CPU_THREADS=6 JULIA_LOAD_PATH="@:@v#.#:@stdlib"
{ header; cd $JT/test; for t in ${*:-worlds precompile reflection Compiler/invalidation}; do echo "== $t"; $J -e "Base.runtests([\"$t\"]; ncores = 6)" 2>&1 | grep -a "Overall\|SUCCESS\|FAILURE\|Test Failed\|Error During Test\|Expression:" | cut -c1-240 | head -30; done; } > $L; cat $L
