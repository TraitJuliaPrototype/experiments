#!/bin/bash
# `map` over a Vector{Any} and the tree of ../big/tails.jl under `all`, alone: instructions (60 calls less 10 calls, one process each, so without start and compiling) and time, next and this stage by turns: logs/mapany.log.   tools-local/onnode.sh -c 2 -m 16G -t 40:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/mapany.log; : > $L
P=$(sed '/^for w in (w_typed/,$d' $H/../big/tails.jl); f=$(mktemp); echo "$P" > $f; echo 'w = getfield(Main, Symbol(ARGS[1])); n = parse(Int, ARGS[2]); w(); GC.gc(); t = [@elapsed(w()) for _ in 1:n]; println(round(1e3 * minimum(t); digits = 2), " ", round(1e3 * sort(t)[n ÷ 2]; digits = 2))' >> $f
for i in 1 2 3 4 5; do for a in next cycle; do ( export A=$a; source $H/common.sh; [ $i = 1 ] && header >> $L; for w in w_map_any w_tree; do v=(); for n in 10 60; do t=$(perf stat -x, -e instructions:u -o $TMPDIR/ma-$a $J -t1 --compile-by-facts=all $f $w $n 2>&1 | tail -1); v+=($(grep instr $TMPDIR/ma-$a | cut -d, -f1)); done; echo "$a	$w	run $i	$(( (v[1] - v[0]) / 50000 ))	k instructions a call	least, median ms: $t" >> $L; done ); done; done
sort -k2,2 -k1,1 $L; rm $f
