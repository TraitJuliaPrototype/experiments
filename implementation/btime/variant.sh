#!/bin/bash
# variant.sh <label> <build dir with driver.jl> [VAR=x ...]: the object by the build script of $SCRIPT, twice, and the program by it against one file.
source "$(dirname "$0")/common.sh"; SCRIPT=${SC:-$SCRIPT}; N=$1; B=$2; shift 2; X=$U/v-$N; mkdir -p $X; d=$X/p; workdir $d; cp $B/driver.jl $d/
{ header; echo "script $SCRIPT"
for i in $(seq ${RUNS:-2}); do t=$(now); obj $d $X/o.a "$@" -- ${FLAGS:-}; echo "object $i: exit $?, $(el $t) s, $(stat -c %s $X/o.a) bytes"; done; grep '^##' $X/o.a.log
t=$(now); obj $d $X/t.a "$@" -- --trace-compile=$X/t.trace --trace-compile-timing ${FLAGS:-}; echo "with trace: $(el $t) s, $(wc -l < $X/t.trace) instances, $(sed 's/^#= *//' $X/t.trace | awk '{s+=$1} END{print s}') ms"; cmp $X/o.a $X/t.a && echo "objects equal"
F="$($J --startup-file=no $JT/usr/share/julia/julia-config.jl --ldflags --ldlibs | tr -d "'")"; lib=$JT/usr/lib; cc -o $X/prog -Wl,--whole-archive $X/o.a -Wl,--no-whole-archive -lm -L$lib -L$lib/julia -Wl,-rpath,$lib -Wl,-rpath,$lib/julia $F -ljulia-internal; echo "link: exit $?, $(stat -c %s $X/prog) bytes"
for f in visit1 visit2 full wrong; do mkdir -p $X/r; (cd $X/r; rm -f *.png; cp $d/*.csv .; $X/prog $f.csv > $f.txt 2>&1; echo "$f: exit $?, $(cat $f.txt *.png 2>/dev/null | md5sum)"); done
header; } > $L/v-$N.log 2>&1; cat $L/v-$N.log
