#!/bin/bash
# gate n324 (../gates) on both arms, engine off and on: logs/checks-<A>-<engine>.log      tools-local/onnode.sh -c 8 -m 48G -t 30:00 -- bash <this>
for A in next edge; do for ENGINE in off on; do ( export A ENGINE; source "$(dirname "$0")/common.sh"; cd $H; L=$H/logs/checks-$A-$ENGINE.log; { header; $J --project=$LIB $I/gates/n324_*.jl 2>&1 | grep -v "^WARN" | cut -c1-300; } > $L; echo "$A $ENGINE: $(grep -c "^PASS" $L) passed, $(tail -1 $L)" ) & done; done; wait
