#!/bin/bash
# chk1-review: the repairs (alt.py) on the hand cases, the ports, the cores, then on the whole corpus.   tools-local/onnode.sh -c 48 -m 180G -t 3:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); D=$H/../../../chk1r-work; cd $H; S=$H/../../../chk1-snap
( source ./common.sh; $J exct.jl > logs/exct.log 2>&1 )
for f in hand2 hand; do LIBS="$D/alt-egal $D/alt-trust $D/alt-names $D/alt-egal+answers+trust" N=11 bash run.sh $f.jl a; done
for k in egal answers trust names egal+answers+trust; do LIB=$D/alt-$k bash ports.sh a & done; wait
for L in $S $D/alt-answers $D/alt-trust $D/alt-names; do LIB=$L bash stage.sh cores.sh a-$(basename $L) > /dev/null 2>&1 & done; wait
grep -h "pass\b.*of\|refused" logs/cores-a-*.log | grep -i "core" | cut -c1-200 | head -20
for k in answers trust names egal+answers+trust; do LIB=$D/alt-$k JOBS=10 bash stage.sh rows.sh a-$k 2>&1 | tail -6 | sed "s/^/$k: /" & done; wait
