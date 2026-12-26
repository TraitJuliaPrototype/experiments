#!/bin/bash
# where the instructions of `map` over a Vector{Any} go under `all`, next and this stage: logs/mapprof.log
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/mapprof.log; : > $L; W1=${1:-w_map_any}
f=$(mktemp); sed '/^for w in (w_typed/,$d' $H/../big/tails.jl > $f; echo "for _ in 1:60; $W1(); end" >> $f
for a in next cycle; do ( export A=$a; source $H/common.sh; header >> $L; d=$TMPDIR/mp-$a; mkdir -p $d; JITDUMPDIR=$d ENABLE_JITPROFILING=1 perf --buildid-dir $d/b record -q -e instructions:u -c 5000011 -o $d/p $J -t1 --compile-by-facts=all $f > /dev/null 2>&1
  perf --buildid-dir $d/b report -i $d/p --stdio -F period,sample,sym --percent-limit 0.4 2>/dev/null | grep -v '^#' | grep . | cut -c1-150 | head -45 >> $L; rm -rf $d ); done; rm $f; cat $L
