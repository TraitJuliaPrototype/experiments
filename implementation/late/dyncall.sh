#!/bin/bash
# what a dynamic call costs whose site answers it: instructions and cycles a call (probes/dyncall.jl, 20 M calls less a run with one).   logs/dyncall<-label>.log
#   tools-local/onnode.sh -c 2 -m 8G -t 15:00 -- bash <this> "<arm…>" [label]      (LIBS=<dir>: with that libjulia-internal, for a runtime alone)
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/dyncall${2:+-$2}.log; for a in $1; do for f in "" --compile-by-facts=all; do [ $a = plain ] && [ -n "$f" ] && continue; ( export A=$a; source $H/common.sh; header; for e in instructions cycles; do v=(); for n in 1 20000001; do v+=($(perf stat -r 5 -x, -e $e:u $J $f $H/probes/dyncall.jl $n 2>&1 > /dev/null | grep ",$e" | cut -d, -f1)); done
echo "$a	${f:-product}	$e a call: $(awk "BEGIN {printf \"%.1f\", (${v[1]} - ${v[0]}) / 2e7}")"; done ); done; done > $L 2>&1; grep "a call" $L
