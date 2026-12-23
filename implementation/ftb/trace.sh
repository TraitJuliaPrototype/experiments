#!/bin/bash
# trace.sh <label> <julia tree> : hello's build with every method the process compiles for itself, timed
source env.sh >/dev/null 2>&1; ulimit -c 0; R=$PWD; H=$R/wt/ftb; l=$1 T=$2; J=$R/$T/julia; o=$(mktemp -d)
export JULIA_DEPOT_PATH=$H/depot-$l:$R/.julia-depot: JULIA_PKG_OFFLINE=true
D=$R/$T/test/trimming/juliac-buildscript.jl; [ -f $D ] || D=$R/$T/contrib/juliac/juliac-buildscript.jl
s=$(date +%s.%N)
$J -t 1 -J $R/$T/usr/lib/julia/sys.so --startup-file=no --history-file=no --trace-compile=$H/logs/$l.trace --trace-compile-timing --output-o $o/o.a --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $D $R/experiments/implementation/w135/apps/hello.jl --output-exe true > $H/logs/$l.out 2>&1
echo "$l $T exit $? $(awk -v a=$s -v b=$(date +%s.%N) 'BEGIN{printf "%.1f",b-a}') s $(hostname)" > $H/logs/$l.res; rm -rf $o
