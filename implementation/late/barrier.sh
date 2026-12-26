#!/bin/bash
# is a function barrier what it is in v1.13.2? Instructions of the function's code an element, and what the one dynamic call costs beside it (probes/barrier.jl); and the dynamic calls a barrier makes, by the dispatch profiler.   logs/barrier<-label>.log
#   tools-local/onnode.sh -c 14 -m 40G -t 30:00 -- bash <this> "<arm…>" [label]
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/barrier${2:+-$2}.log; export H; P="loop mapsum closure struct dict strings sort broadcast type matrix comprehension enumerate fill wrapper wrapsum basemap passedon keyword missing columns"
one() { ( export A=$1; f=$3; [ "$f" = product ] && f=; source $H/common.sh; i() { perf stat -r 3 -x, -e instructions:u $J -t1 $f $H/probes/barrier.jl $1 $2 $3 2>&1 > /dev/null | grep instr | cut -d, -f1; }
  dyn() { JULIA_DISPATCH_PROFILE=1 $J -t1 $f $H/probes/barrier.jl $1 $2 1000 2>&1 | awk '/by callee method/ {o = 1; next} /^--/ {o = 0} o && $1 >= 1000 {s += $1} END {printf "%d", s}'; }
  a=$(i $2 1000 1000); b=$(i $2 61000 1000); c=$(i $2 100000 1); d=$(i $2 1100000 1); n=-; [ $1 = plain ] || n=$(awk "BEGIN {printf \"%.2f\", ($(dyn $2 80000) - $(dyn $2 40000)) / 4e4}")
  echo "$2	$3	$1	$(awk "BEGIN {printf \"%.3f\t%.1f\", (($b - $a) / 6e4 - ($d - $c) / 1e6) / 999, ($d - $c) / 1e6}")	$n" ); }
export -f one; { for a in $1; do ( export A=$a; source $H/common.sh; header ); done; echo "program	setting	build	instructions an element	a call at one element	dynamic calls a round"
for p in $P; do for a in $1; do echo "$a $p product"; [ $a = plain ] || echo "$a $p --compile-by-facts=all"; done; done | xargs -P 12 -L 1 bash -c 'one $0 $1 $2' | sort
awk '1' /proc/loadavg; } > $L 2>&1; cat $L
