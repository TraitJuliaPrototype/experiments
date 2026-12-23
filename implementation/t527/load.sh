#!/bin/bash
# t527 (E-914): a load from the images: instructions, the invalidation log's entries, and the absence edges it brings; the form of
# ../m510-review/load.sh.     TREE=wt/<tree> load.sh
source "$(dirname "$0")/common.sh"; cd $H; o=$H/logs/load-$L.log; header > $o; export JULIA_NUM_THREADS=1; D=$(mktemp -d -p $R/wt/t527-depot)
for p in TraitWorld TraitDifferentialEquations; do
  P=$LIB; [ $p = TraitWorld ] || P=$R/$p
  set -- $JT/julia -t1 --startup-file=no --project=$P
  "$@" -e "using $p" > $D/o 2>&1 && "$@" -e "using $p" > $D/o 2>&1 || { echo "using $p FAILED $(tail -2 $D/o)" >> $o; continue; }
  perf stat -r 5 -x, -e instructions:u -o $D/ps "$@" -e "using $p" > /dev/null 2>&1
  echo "using $p $(grep instr $D/ps | awk -F, '{printf "%.3f G instructions (+- %s)", $1/1e9, $4}')" >> $o
  "$@" -e "const l = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1); using $p; ccall(:jl_debug_method_invalidation, Any, (Cint,), 0); println(\"  the log: \", length(l), \" entries, \", count(x -> x isa Core.MethodInstance || x isa Core.CodeInstance, l), \" code\")" >> $o 2>&1
  "$@" edges.jl $p >> $o 2>&1
done
stat -c '%n %s' $JT/usr/lib/julia/sys.so $JT/usr/lib/julia/sysfacts.so >> $o
for k in plain sets; do for n in 0 1000; do perf stat -r 3 -x, -e instructions:u -o $D/p$n $JT/julia --startup-file=no -t1 --project=$LIB cost.jl $k $n > /dev/null 2>> $o; done
  echo "$k assertions, inferred: $(cat $D/p1000 $D/p0 | grep instr | awk -F, 'NR==1 {a=$1; e=$4} NR==2 {printf "%.3f M instructions per function (+- %s)", (a-$1)/1e9, e}')" >> $o; done
$JT/julia --startup-file=no -t1 --project=$LIB rtypes.jl > logs/rtypes-$L.log 2>&1
rm -r $D; cat $o
