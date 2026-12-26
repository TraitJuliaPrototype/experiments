#!/bin/bash
# what a dynamic call costs, averaged over 600 call sites (probes/sitecall.jl): instructions and cycles a call, the least and the mean of K runs.   logs/sitecall<-label>.log
#   tools-local/onnode.sh -c 2 -m 8G -t 30:00 -- bash <this> "<arm…>" [label]
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/sitecall${2:+-$2}.log; K=${K:-8}
for a in $1; do for f in "" --compile-by-facts=all; do [ $a = plain ] && [ -n "$f" ] && continue; ( export A=$a; source $H/common.sh; header; for w in one two; do for e in instructions cycles; do for i in $(seq $K); do v=(); for n in 1000 21000; do v+=($(perf stat -x, -e $e:u $J $f $H/probes/sitecall.jl $n $w 2>&1 > /dev/null | grep ",$e" | cut -d, -f1)); done; echo $(( (v[1] - v[0]) / 12000 )); done | sort -n | awk -v t="$a	${f:-product}	$w	$e" '{s += $1; if (NR == 1) m = $1} END {printf "%s a call: mean %.1f, least %.1f\n", t, s / NR / 1000, m / 1000}'; done; done ); done; done > $L 2>&1; grep "a call" $L
