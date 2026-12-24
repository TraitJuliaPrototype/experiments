#!/bin/bash
# chk1-review: the rules `conc` and `handed` alone on the cases they are for, then the four repairs asked for together on everything (label c).
#     tools-local/onnode.sh -c 44 -m 180G -t 2:00:00 -- bash <this>
HR=$(cd "$(dirname "$0")" && pwd); D=$HR/../../../chk1r-work; cd $HR; A="$D/alt-egal+answers+conc+handed"
LIBS="$D/alt-conc" N=12 bash run.sh hand2.jl c & LIBS="$D/alt-conc" N=12 bash run.sh hand.jl c & LIBS="$D/alt-handed" N=12 bash run.sh assume.jl c & wait
for f in gen_handed gen_needs hand hand2 hand3 assume; do LIBS="$A" N=40 bash run.sh $f.jl c; done
LIB=$A bash ports.sh c
LIB=$A bash stage.sh cores.sh c > /dev/null 2>&1; grep -h "pass .*refused .*not yet" logs/cores-c.log | cut -c1-200
LIB=$A JOBS=40 bash stage.sh rows.sh c 2>&1 | tail -6
for f in hand hand2; do AHEAD=1 TL=600 LIBS="chk1-snap" N=40 bash run.sh $f.jl ahead "^(?!R:later-less)"; done
