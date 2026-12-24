#!/bin/bash
# chk1-review: the final counts (label b), before and on the stage, and with the repairs; then what passes, built at the calls' own types (label ahead).
#     tools-local/onnode.sh -c 44 -m 180G -t 3:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); D=$H/../../../chk1r-work; cd $H
for f in gen_handed gen_needs hand hand2 assume; do LIBS="chk1-snap chk1-base $D/alt-egal+answers+trust" N=14 bash run.sh $f.jl b; done
for f in gen_handed gen_needs hand hand2; do AHEAD=1 TL=600 LIBS="chk1-snap" N=40 bash run.sh $f.jl ahead "^(?!R:later-less)"; done      # (its closed check had not ended after 5 minutes)
