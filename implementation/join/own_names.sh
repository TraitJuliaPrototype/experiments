#!/bin/bash
# which code the first round infers anew, with the ODE port before stage ode and after it: join-tmp/own-<arm>.txt; what differs: logs/own-names.log      tools-local/onnode.sh -c 4 -m 30G -t 0:20:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); export ENGINE=off STORE=1 DSET=parts
for a in oldode join; do ( export STAGE=$a; source $D/common.sh; cd $TMPDIR/parts; $J --project=$WORK $D/probes/own_names.jl < /dev/null > $TMPDIR/own-$a.txt 2>&1; for k in $(seq 200); do ls ${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done ); done
