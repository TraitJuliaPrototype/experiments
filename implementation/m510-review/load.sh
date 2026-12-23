#!/bin/bash
# m510-review (E-896): a load from the images: instructions of the process, and how many entries the invalidation log has
# (`jl_debug_method_invalidation`), the trees side by side; the form of ../m510/load.sh.    load.sh <tree> ...
source "$(dirname "$0")/common.sh"
one() { local t=$R/wt/$1 L=$H/logs/load-$1.log p D; D=$(tmpd); mkdir -p $R/wt/m510r-depot/$1
  export JULIA_DEPOT_PATH=$R/wt/m510r-depot/$1:$R/.julia-depot: JULIA_NUM_THREADS=1; JT=$t; ARM=$1; echo "# perf stat -r 5, one thread; $(header)" > $L
  for p in TraitWorld TraitDifferentialEquations; do
    set -- $t/julia -t1 --startup-file=no --project=$([ $p = TraitWorld ] && echo $LIB || echo $R/$p) -e "using $p"
    "$@" > $D/o 2>&1 && "$@" > $D/o 2>&1 || { echo "using $p FAILED $(tail -2 $D/o)" >> $L; continue; }
    perf stat -r 5 -x, -e instructions:u -o $D/ps "$@" > /dev/null 2>&1
    echo "using $p $(grep instr $D/ps | awk -F, '{printf "%.3f G instructions (+- %s)", $1/1e9, $4}')" >> $L
    ${@:1:4} -e "const l = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1); using $p; ccall(:jl_debug_method_invalidation, Any, (Cint,), 0); println(\"  the log: \", length(l), \" entries, \", count(x -> x isa Core.MethodInstance || x isa Core.CodeInstance, l), \" code\")" >> $L 2>&1
  done; echo done >> $L; }
for t; do one $t & done; wait; cat $H/logs/load-*.log
