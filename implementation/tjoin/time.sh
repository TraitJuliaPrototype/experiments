#!/bin/bash
# probes/time.jl by turns, one process at a time, on each arm; five rounds.   tools-local/onnode.sh -c 4 -m 30G -t 0:40:00 -- bash <this> [arm …]     logs/time.log
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/time.log; as=${@:-base tjoin}; : > $L
for a in $as; do ( A=$a; source $H/common.sh; header >> $L; $J $H/probes/time.jl $a > /dev/null 2>&1 ); done
for i in 1 2 3 4 5; do for a in $as; do ( A=$a; source $H/common.sh; $J $H/probes/time.jl $a >> $L 2>&1 ); done; done; cat $L
