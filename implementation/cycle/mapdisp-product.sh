#!/bin/bash
# as mapdisp.sh and chains.sh, in the product setting: logs/mapdisp-product.log; and the calls of `closed_inputs_differ` with their types.   tools-local/onnode.sh -c 2 -m 16G -t 10:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/mapdisp-product.log; : > $L
f=$(mktemp); sed '/^for w in (w_typed/,$d' $H/../big/tails.jl > $f; g=$(mktemp); cp $f $g; echo 'w_map_any(); ccall(:jl_dispatch_profile_reset, Cvoid, ()); for _ in 1:10; w_map_any(); end' >> $f
for a in next cycle; do ( export A=$a; source $H/common.sh; header; JULIA_DISPATCH_PROFILE=1 $J -t1 $f 2>&1 | cut -c1-200 | grep "path\|00000\|99" | head -12; $J -t1 $H/probes/chains.jl $g 2>&1 | cut -c1-300 ) >> $L; done
( export A=cycle; source $H/common.sh; echo "== closed_inputs_differ(::Any, ::Any), its calls that dispatch or are of no known type"; $J -e 'const C = Base.Compiler; using InteractiveUtils; ci = only(code_typed(C.closed_inputs_differ, (Any, Any); optimize = false)); for (i, s) in enumerate(ci.first.code); s isa Expr && s.head in (:call, :(=)) && println(i, "  ", s, "  :: ", ci.first.ssavaluetypes[i]); end' 2>&1 | cut -c1-200 ) >> $L; rm $f $g; cat $L
