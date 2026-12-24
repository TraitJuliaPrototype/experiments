#!/bin/bash
# c1.sh: way C: today's trimmed build with less work, one variant at a time on a node of 8 cores: the object's time, the
# link's, the size, the run; then the build sampled (perf) and shared out by phase (../ftb/p2/phases.py)
source $(dirname $0)/env.sh; cd $W; D=$W/proj; S=$JR/usr/share/julia/juliac/juliac-buildscript.jl; [ -f $S ] || S=$(ls $JR/test/trimming/juliac-buildscript.jl $JR/contrib/juliac/juliac-buildscript.jl 2>/dev/null | head -1)
F="$($J $JR/usr/share/julia/julia-config.jl --ldflags --ldlibs)"; L=$JR/usr/lib
obj() { local o=$1; shift; env $1 $JR/julia -t 1 -J $L/julia/sys.so --startup-file=no --history-file=no --project=$D --output-o $o --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe ${@:2} $S $W/c-driver.jl --output-exe true > $o.log 2>&1; }
one() { local n=$1; shift; local t=$(now); obj $W/c-$n.a "$@"; local r=$? a=$(el $t); t=$(now); cc -o c-$n -Wl,--whole-archive c-$n.a -Wl,--no-whole-archive -lm -L$L -L$L/julia -Wl,-rpath,$L -Wl,-rpath,$L/julia $F -ljulia-internal; local b=$(el $t); t=$(now); ./c-$n visit2.csv > c-$n.txt; echo "$n: exit $r, object $a s, link $b s, $(stat -c %s c-$n) bytes, run $(el $t) s, text $(cmp c-$n.txt c-asis.txt && echo equal)"; }
{ hostname; cut -d' ' -f1-3 /proc/loadavg; echo "script $S"
one asis A=1; one asis A=1; one threads8 JULIA_IMAGE_THREADS=8; one threads1 JULIA_IMAGE_THREADS=1; one O1 A=1 -O1; one O0 A=1 -O0
perf record -F 199 -g -o $W/tmp/c1.perf env JULIA_IMAGE_THREADS=1 $JR/julia -t 1 -J $L/julia/sys.so --startup-file=no --project=$D --output-o c-p.a --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $S $W/c-driver.jl --output-exe true > /dev/null 2>&1
perf script -i $W/tmp/c1.perf 2>/dev/null | python3 $Q/../ftb/p2/phases.py; } 2>&1 | tee $Q/logs/c1.log
