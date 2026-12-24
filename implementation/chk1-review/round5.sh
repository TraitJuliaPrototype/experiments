#!/bin/bash
# chk1-review: the repairs asked for together (label d).   tools-local/onnode.sh -c 40 -m 170G -t 2:00:00 -- bash <this>
HR=$(cd "$(dirname "$0")" && pwd); D=$HR/../../../chk1r-work; cd $HR; A="$D/alt-egal+answers+asserts+conc+handed"
for f in gen_handed gen_needs hand hand2 hand3 assume; do LIBS="$A" N=14 bash run.sh $f.jl d; done
LIB=$A bash ports.sh d
LIB=$A bash stage.sh cores.sh d > /dev/null 2>&1; grep -h "pass .*refused .*not yet" logs/cores-d.log | cut -c1-200
LIB=$A JOBS=36 bash stage.sh rows.sh d 2>&1 | tail -6
for f in hand4; do LIBS="$A chk1-snap chk1-base" N=1 bash run.sh $f.jl d; done
