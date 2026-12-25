#!/bin/bash
# the first check, round by round, with the ODE port before stage ode (oldode) and after it (join): what a round infers and its time (../kept/rounds.jl). logs/check-parts.log
#   tools-local/onnode.sh -c 4 -m 30G -t 0:20:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); export ENGINE=off STORE=1 DSET=parts
for i in 1 2 3; do for a in oldode join; do ( export STAGE=$a; source $D/common.sh; cd $TMPDIR/parts; [ $i = 1 ] && header; echo "== $a $i"; $J --project=$WORK $I/kept/rounds.jl < /dev/null 2>&1 | head -60
 for k in $(seq 200); do ls ${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done ); done; done > $D/logs/check-parts.log
