#!/bin/bash
# plain code's speed and `print` under `all`: `price`'s thirteen programs (../big/tails.jl), v1.13.2, next and this stage by turns, 3 processes per arm: logs/tails.log.    tools-local/onnode.sh -c 4 -m 24G -t 1:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/tails.log; T=$H/../big/tails.jl
one() { ( export A=$1; source $H/common.sh; echo "### $2 run $4"; TAILS_SEAL=0 $J $3 $T 2>&1 ); }
{ for A in plain next cycle; do ( export A; source $H/common.sh; header ); done
for i in 1 2 3; do one plain plain "" $i; one next next "" $i; one cycle cycle "" $i; one next next-all --compile-by-facts=all $i; one cycle cycle-all --compile-by-facts=all $i; done; } > $L
python3 $H/../price/tails.py $L >> $L; sed -n '/^SUM/,$p' $L
