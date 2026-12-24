#!/bin/bash
# comp: finding 662: each case of pass-not-build.jl as a trimmed program.   tools-local/onnode.sh -c 12 -m 80G -t 30:00 -- bash <this>
source "$(dirname "$0")/common.sh"; ARMS=typed bash $H/arms.sh $H/pass-not-build.jl > $LOGS/pass-not-build.log 2>&1
for i in 1 2 3 4 5 6 7 8 9; do PROG=$H/probes/pnb$i.jl bash $H/trim.sh typed > $WORK/pnb$i.res 2>&1 & done; wait; for i in 1 2 3 4 5 6 7 8 9; do cat $WORK/pnb$i.res; done | tee $LOGS/pass-not-build-trim.log
