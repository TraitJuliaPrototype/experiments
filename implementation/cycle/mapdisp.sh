#!/bin/bash
# the dispatches of ten calls of `map` over a Vector{Any} under `all`, by callee and by the path of the lookup (the runtime's dispatch profiler), next and this stage: logs/mapdisp.log.   tools-local/onnode.sh -c 2 -m 16G -t 10:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/mapdisp.log; : > $L
f=$(mktemp); sed '/^for w in (w_typed/,$d' $H/../big/tails.jl > $f; echo 'w_map_any(); ccall(:jl_dispatch_profile_reset, Cvoid, ()); for _ in 1:10; w_map_any(); end' >> $f
for a in next cycle; do ( export A=$a; source $H/common.sh; header >> $L; JULIA_DISPATCH_PROFILE=1 $J -t1 --compile-by-facts=all $f 2>&1 | cut -c1-230 | head -34 >> $L ); done; rm $f; cat $L
