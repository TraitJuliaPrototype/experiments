#!/bin/bash
# `map` over a Vector{Any} under `all`, this stage, without and with the runtime's site memo (JULIA_SITE_MEMO=1): where `getindex` of a tuple is found, instructions and time: logs/memo.log.   tools-local/onnode.sh -c 2 -m 16G -t 10:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/memo.log; source $H/common.sh; header > $L; f=$(mktemp); sed '/^for w in (w_typed/,$d' $H/../big/tails.jl > $f
echo 'w_map_any(); ccall(:jl_dispatch_profile_reset, Cvoid, ()); n = parse(Int, ARGS[1]); t = minimum(@elapsed(w_map_any()) for _ in 1:n); println("least ", round(1e3t; digits = 1), " ms")' >> $f
for m in 0 1; do export JULIA_SITE_MEMO=$m; echo "== site memo $m: $(JULIA_DISPATCH_PROFILE=1 $J -t1 --compile-by-facts=all $f 10 2>&1 | grep -m1 'Base.getindex  tuple')" >> $L
for i in 1 2 3; do v=(); for n in 10 60; do t=$(perf stat -x, -e instructions:u -o $TMPDIR/mm $J -t1 --compile-by-facts=all $f $n 2>&1 | tail -1); v+=($(grep instr $TMPDIR/mm | cut -d, -f1)); done; echo "   $(( (v[1] - v[0]) / 50000000 )) M instructions a call, $t" >> $L; done; done; rm $f; cat $L
