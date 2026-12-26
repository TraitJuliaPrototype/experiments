#!/bin/bash
# the stage's gates on an arm.   A=<arm> tools-local/onnode.sh -c 6 -m 40G -t 30:00 -- bash <this> [gate …]        logs/gates-<A>.log
source "$(dirname "$0")/common.sh"; L=$H/logs/gates-$A.log; { header; for g in ${*:-n346}; do f=$(ls $I/gates/${g}_*.jl); echo "== $(basename $f)"; $J --project=$LIB $f 2>&1 | cut -c1-400; done; } > $L; grep -a "==\|WRONG\|PASS\|: OK\|FAIL\|ERROR\|pieces\|boxed" $L
