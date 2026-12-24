#!/bin/bash
# the Compiler's own tests, base and stage.   onnode.sh -c 12 -m 80G -t 1:30:00 -- bash <this>
source "$(dirname "$0")/common.sh"; o=$W/ctests; mkdir -p $o
for a in ${ARMS:-base stage}; do ( tree $a; $J -e 'Base.runtests(["Compiler"]; ncores=6)' > $o/$a.log 2>&1; echo "EXIT $?" >> $o/$a.log ) & done; wait
{ header; for a in ${ARMS:-base stage}; do echo "== $a"; grep -a "^Compiler.*|\|Overall\|SUCCESS\|FAILURE\|^EXIT\|Test Failed\|Error in testset" $o/$a.log | cut -c1-200; done; } > $H/logs/ctests.log; cat $H/logs/ctests.log
