#!/bin/bash
# times2.jl by turns, `base`, `switch` and this stage, two runs each on one node, with the instructions of a module (a run of 6 less one of 2): logs/times2.log
#     tools-local/onnode.sh -c 4 -m 30G -t 1:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/times2.log
{ for i in ${RUNS:-1 2}; do for s in ${ARMS:-base switch turn}; do ( export STAGE=$s ENGINE=on; source $H/common.sh; header; $J --project=$LIB -e "using TraitWorld"; v=()
    for n in 2 6; do N=$n perf stat -x, -e instructions:u -o $TMPDIR/t2-$s $J --project=$LIB $H/times2.jl > $TMPDIR/t2out-$s; v+=($(grep instr $TMPDIR/t2-$s | cut -d, -f1)); done
    cat $TMPDIR/t2out-$s; echo "== $s run $i: $(( (v[1] - v[0]) / 4000000 )) M instructions a module" ); done; done; } > $L 2>&1; cat $L
