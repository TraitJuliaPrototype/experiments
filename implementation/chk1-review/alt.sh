#!/bin/bash
# chk1-review: the stricter rules (alt.py) on every file of cases and on the ports.   tools-local/onnode.sh -c 44 -m 170G -t 1:30:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); D=$H/../../../chk1r-work; l=$1
for f in ${FILES:-gen_handed gen_needs hand}; do LIBS="$D/alt-bound $D/alt-answers $D/alt-both" N=12 bash $H/run.sh $f.jl $l; done
for L in chk1-snap $D/alt-bound $D/alt-answers $D/alt-both; do LIB=$L bash $H/ports.sh $l & done; wait
