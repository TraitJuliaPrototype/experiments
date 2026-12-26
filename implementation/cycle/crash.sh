#!/bin/bash
# finding 1039: a trimmed build from a session under `all`, on a new depot, N times.   A=<arm> TWLIB=<library> tools-local/onnode.sh -c 8 -m 60G -t 1:30:00 -- bash <this> <label> [n]
source "$(dirname "$0")/common.sh"; L=$1; N=${2:-1}; X=$W/cycle-tmp/crash; mkdir -p $X
for i in $(seq $N); do ( D=$X/depot-$L-$i; rm -rf $D; mkdir -p $D; export JULIA_DEPOT_PATH=$D:$R/.julia-depot: TMPDIR=$X/tmp-$L-$i; rm -rf $TMPDIR; mkdir -p $TMPDIR; cp $H/probes/crashprog.jl $TMPDIR/prog.jl; cd $TMPDIR; cp $WORK/visit1.csv .
  { header; $J --compile-by-facts=all --project=$WORK -e 'include("prog.jl"); r = try; make_executable(main, "prog"; keep = true); "BUILT"; catch e; e isa TraitWorld.BuildError || rethrow(); print(e.log); string("FAILED ", e.what); end; println(r)' 2>&1 | tail -${TAIL:-150}; [ -x prog ] && { ls -l prog | cut -d" " -f5; ./prog visit1.csv; }; } > $X/$L-$i.log 2>&1 ) & [ -n "$PAR" ] || wait; done; wait
for i in $(seq $N); do echo "== $L $i"; grep -h "^BUILT\|^FAILED\|signal\|^SUM\|^node" $X/$L-$i.log; done
