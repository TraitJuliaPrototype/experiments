#!/bin/bash
# where the instructions of a dynamic call go: perf's samples of instructions by symbol, scaled to instructions a call (probes/dyncall.jl), in the arms given.   logs/callprof<-label>.log
#   tools-local/onnode.sh -c 2 -m 8G -t 15:00 -- bash <this> "<arm…>" [label] [probe]
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/callprof${2:+-$2}.log; for a in $1; do for f in "" --compile-by-facts=all; do [ $a = plain ] && [ -n "$f" ] && continue; ( export A=$a; source $H/common.sh; header; echo "== $a ${f:-product}"
  d=$TMPDIR/perf-$a$f.data; P=$H/probes/${3:-dyncall}.jl; b=$(perf stat -x, -e instructions:u $J $f $P 1 2>&1 >/dev/null | grep instr | cut -d, -f1)
  perf --buildid-dir $TMPDIR/buildid record -q -o $d -e instructions:u -c 1000003 $J $f $P 100000001 > /dev/null 2>&1
  perf --buildid-dir $TMPDIR/buildid report -i $d --stdio -F period,sym -t ';' --percent-limit 0.3 2>/dev/null | grep -v '^#' | grep . | awk -F';' '{printf "%8.1f  %s\n", $1 / 1e8, $2}'; rm -f $d ); done; done > $L 2>&1; cat $L
