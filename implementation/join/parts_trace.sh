#!/bin/bash
# what the first check of a new session compiles, with the ODE port before stage ode and after it: Julia's own list, with times; two runs each, their stores already filled by parts.sh.
# logs/parts-trace-<arm>-<run>.txt are in join-tmp; the difference: logs/parts-trace.log      tools-local/onnode.sh -c 4 -m 30G -t 0:20:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); export ENGINE=off STORE=1 DSET=parts; T=/p/projects/coen/julia-trait-bound/wt/join-tmp
for i in 1 2 3; do for a in oldode join; do ( export STAGE=$a; source $D/common.sh; cd $TMPDIR/parts; $J --trace-compile=$T/pt-$a-$i.txt --trace-compile-timing --project=$WORK $I/kept/ask.jl < /dev/null 2>/dev/null | grep ' ms' | tr '\n' ' '; echo " $a $i"
 for k in $(seq 200); do ls ${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done ); done; done
