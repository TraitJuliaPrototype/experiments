#!/bin/bash
# FT-1b: rule 15 in a juliac build. A plain program's own call that can only raise is a warning, as on Julia without
# the design; the same program, whose driver asks (`trim_program!`, as make_executable's does), is refused.
#     ft1b_build.sh <julia tree>       -> logs/ft1b-build-{plain,asks}.log
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); T=$R/$1; J=$T/julia
LIB=$($J --startup-file=no -e 'print(joinpath(Sys.BINDIR, "..", "lib"))')
O=$(mktemp -d)
for p in plain asks; do
  $J -t 1 -J $LIB/julia/sys.so --startup-file=no --history-file=no --output-o $O/$p-o.a --output-incremental=no \
    --strip-ir --strip-metadata --experimental --trim=safe $T/test/trimming/juliac-buildscript.jl $H/ft1b_build/$p.jl \
    --output-exe true > $H/logs/ft1b-build-$p.log 2>&1
  echo "object: exit $?" >> $H/logs/ft1b-build-$p.log
done
rm -rf $O
