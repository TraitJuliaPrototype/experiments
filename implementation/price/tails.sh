#!/bin/bash
# tails.sh (part C): the review's thirteen programs of plain, loosely typed code (../big/tails.jl, unchanged), N processes per arm by turns; the
# least of nine further calls each. Arms: v1.13.2; the stage in its product setting, under `all`, and under `all` with the script's own functions
# owner-only; the base under `all`.   tools-local/onnode.sh -c 4 -m 24G -t 1:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); N=${N:-3}; L=$H/logs/tails${LABEL:+-$LABEL}.log; STAGE=${STAGE:-stage}; T=$H/../big/tails.jl
one() { ( export A=$1; source $H/common.sh; echo "### $2 run $5"; TAILS_SEAL=$4 $J $3 $T 2>&1 ); }
{ for A in plain base $STAGE; do ( export A; source $H/common.sh; header ); done
for i in $(seq 1 $N); do
  one plain plain "" 0 $i; one $STAGE product "" 0 $i; one $STAGE all --compile-by-facts=all 0 $i; one $STAGE sealed --compile-by-facts=all 1 $i; one base base-all --compile-by-facts=all 0 $i
done; cat /proc/loadavg; } > $L; python3 $H/tails.py $L >> $L; sed -n '/^SUM/,$p' $L
