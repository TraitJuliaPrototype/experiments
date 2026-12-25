#!/bin/bash
# tails.sh: the thirteen programs of ../big/tails.jl in v1.13.2, the product setting, `all` and "mixed", N processes each by turns.
#   tools-local/onnode.sh -c 4 -m 24G -t 1:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); P=$H/../price; N=${N:-3}; L=$H/logs/tails.log; T=$H/../big/tails.jl
one() { ( export A=$1; source $P/common.sh; echo "### $2 run $4"; TAILS_SEAL=0 $J $3 $T 2>&1 ); }
{ for A in plain stage; do ( export A; source $P/common.sh; header ); done
for i in $(seq 1 $N); do one plain plain "" $i; one stage product "" $i; one stage all --compile-by-facts=all $i; one stage mixed "--compile-by-facts=all -L $H/mixed.jl" $i; done; cat /proc/loadavg; } > $L
