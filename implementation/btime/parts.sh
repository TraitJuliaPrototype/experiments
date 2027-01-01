#!/bin/bash
# parts.sh <build dir with driver.jl> [label]: the parts of a build, each alone: the object (LLVM's own timers; then sampled), julia-config, the link.
#   tools-local/onnode.sh -c 8 -m 48G -t 40:00 -- <this> <dir>
source "$(dirname "$0")/common.sh"; B=$1; N=${2:-parts}; X=$U/$N; mkdir -p $X; d=$X/p; workdir $d; cp $B/driver.jl $d/
{ header
for i in 1 2; do t=$(now); obj $d $X/o.a JULIA_IMAGE_TIMINGS=1 --; echo "object $i: exit $?, $(el $t) s, $(stat -c %s $X/o.a) bytes"; done
grep -v '^ *$' $X/o.a.log | head -80
t=$(now); F="$($J --startup-file=no $JT/usr/share/julia/julia-config.jl --ldflags --ldlibs | tr -d "'")"; echo "julia-config: $(el $t) s"
lib=$JT/usr/lib; t=$(now); cc -o $X/prog -Wl,--whole-archive $X/o.a -Wl,--no-whole-archive -lm -L$lib -L$lib/julia -Wl,-rpath,$lib -Wl,-rpath,$lib/julia $F -ljulia-internal; echo "link: exit $?, $(el $t) s, $(stat -c %s $X/prog) bytes"
t=$(now); obj $d $X/t.a -- --trace-compile=$X/t.trace --trace-compile-timing; echo "with trace: $(el $t) s, $(wc -l < $X/t.trace) instances compiled for the process, $(awk '{s+=$2} {gsub("#=","",$1)} END{print s}' $X/t.trace) ms"
PRE="perf --buildid-dir $U/buildid record -F 499 -g -o $X/o.perf" ; t=$(now); obj $d $X/p.a --; echo "sampled: $(el $t) s"; PRE=
perf --buildid-dir $U/buildid script -i $X/o.perf -F comm,tid,time,ip,sym,dso 2> /dev/null > $X/o.script; ls -la $X/o.perf $X/o.script
python3 -I $I/ftb/p2/phases.py < $X/o.script
header; } > $L/$N.log 2>&1; cat $L/$N.log
