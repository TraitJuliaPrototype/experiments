#!/bin/bash
# probes/join_copies.jl by turns on base and wrap, three rounds: logs/join-copies.log.     tools-local/onnode.sh -c 2 -m 12G -t 0:15:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/join-copies.log; : > $L
for a in base rel; do ( A=$a; source $H/common.sh; header >> $L ); done
for i in 1 2 3; do for a in base rel; do ( A=$a; source $H/common.sh; $J $H/../wrap/probes/join_copies.jl $a >> $L 2>&1 ); done; done; cat $L
