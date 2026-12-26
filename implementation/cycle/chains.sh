#!/bin/bash
# probes/chains.jl under `all`: v1.13.2 has no such setting, so next and this stage: logs/chains.log.   tools-local/onnode.sh -c 2 -m 16G -t 10:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/chains.log; : > $L; f=$(mktemp); sed '/^for w in (w_typed/,$d' $H/../big/tails.jl > $f
for a in next cycle; do ( export A=$a; source $H/common.sh; header; $J -t1 --compile-by-facts=all $H/probes/chains.jl $f 2>&1 | cut -c1-300 ) >> $L; done; rm $f; cat $L
