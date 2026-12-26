#!/bin/bash
# part 1's condition on plain Julia: the instructions of its inference (infer.jl), before the stage's compiler change (cycle-julia) and with it: logs/infer.log
#     tools-local/onnode.sh -c 2 -m 12G -t 40:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/infer.log
{ for i in 1 2 3; do for s in ${ARMS:-switch turn}; do ( export STAGE=$s ENGINE=off; source $H/common.sh; [ $i = 1 ] && header | head -1; v=()
    for n in 1 3; do perf stat -x, -e instructions:u -o $TMPDIR/inf $J -t1 $H/infer.jl $n > $TMPDIR/infout; v+=($(grep instr $TMPDIR/inf | cut -d, -f1)); done
    echo "$s run $i: $(( (v[1] - v[0]) / 2000000 )) M instructions a round; $(cat $TMPDIR/infout)" ); done; done; } > $L 2>&1; cat $L
