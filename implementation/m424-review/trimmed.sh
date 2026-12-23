#!/bin/bash
# m424-review (E-820): prog/trimmed.jl as a session and as a trimmed binary.   trimmed.sh <label>   (JT=<julia tree>)
source "$(dirname "$0")/common.sh"; o=$H/logs/trimmed-$1.log; header > $o; d=$(mktemp -d); L=$JT/usr/lib
$J -e 'using TraitWorld' >> $o 2>&1
echo "session:" >> $o; $J $H/prog/trimmed.jl >> $o 2>&1
$J -t 1 -J $L/julia/sys.so --history-file=no --output-o $d/p.a --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $JT/test/trimming/juliac-buildscript.jl $H/prog/trimmed.jl --output-exe true > $d/log 2>&1; echo "build exit $?" >> $o; grep -aE '^(Verifier|Error|Warning|Trim)|error|ERROR' $d/log | head -20 >> $o
eval cc -o $d/p -Wl,--whole-archive $d/p.a -Wl,--no-whole-archive -lm -L$L -L$L/julia -Wl,-rpath,$L -Wl,-rpath,$L/julia $($J $JT/usr/share/julia/julia-config.jl --ldflags --ldlibs | tr '\n' ' ') -ljulia-internal >> $o 2>&1
echo "binary:" >> $o; timeout -s KILL 60 $d/p >> $o 2>&1; echo "exit $?" >> $o; rm -rf $d; cat $o
