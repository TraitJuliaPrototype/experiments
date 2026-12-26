#!/bin/bash
# is the difference of `map` over a Vector{Any} under `all` one of code or of places? A call's slot in the runtime's call cache is a hash of its return address (gf.c, jl_lookup_generic_). The same calls after K unrelated
# small functions were compiled, which moves the code compiled after them: logs/mapplace.log.   tools-local/onnode.sh -c 12 -m 60G -t 40:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/mapplace.log; : > $L; export H
f=$(mktemp); { echo 'for i in 1:parse(Int, ARGS[1]); s = Symbol("shift", i); @eval $s(x) = x * $i + 1; @eval $s(3); end'; sed '/^for w in (w_typed/,$d' $H/../big/tails.jl; echo 'n = parse(Int, ARGS[2]); for _ in 1:n; w_map_any(); end'; } > $f; export f
one() { export A=$1; source $H/common.sh; v=(); for n in 10 60; do o=$(mktemp); perf stat -x, -e instructions:u -o $o $J -t1 --compile-by-facts=all $f $2 $n > /dev/null 2>&1; v+=($(grep instr $o | cut -d, -f1)); rm $o; done; echo "$1	$2 functions first	$(( (v[1] - v[0]) / 50000000 )) M instructions a call"; }
export -f one; ( A=next; source $H/common.sh; header ) >> $L; ( A=cycle; source $H/common.sh; header ) >> $L; echo "randomize_va_space $(cat /proc/sys/kernel/randomize_va_space)" >> $L
for k in 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 20 25 30 35; do for a in next cycle; do echo "$a $k"; done; done | xargs -P 10 -L 1 bash -c 'one $0 $1' | sort -k1,1 -k2,2n >> $L
for a in next cycle; do grep "^$a	" $L | awk -v a=$a '{v[NR] = $5; s += $5} END {asort(v); printf "SUM %s: %d places, least %d, median %d, mean %d, largest %d\n", a, NR, v[1], v[int((NR + 1) / 2)], s / NR, v[NR]}'; done >> $L; cat $L; rm $f
