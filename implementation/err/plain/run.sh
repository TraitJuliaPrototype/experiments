#!/bin/bash
# run.sh : the flag: plain code on the base's julia and the stage's, without the library: a session, and Julia's own --trim of its test programs and two more.
#     tools-local/onnode.sh -c 8 -m 40G -t 1:00:00 -- bash <this>
R=/p/projects/coen/julia-trait-bound; EH=$R/wt/err-exp/implementation/err; export JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/err-tmp
one() { # <base|stage> <program>
  T=$R/wt/ops-julia2; [ $1 = stage ] && T=$R/wt/err-julia; J=$T/julia; O=$TMPDIR/plain-$1; mkdir -p $O; n=$(basename $2 .jl); LIB=$T/usr/lib
  $J -t 1 -J $LIB/julia/sys.so --startup-file=no --history-file=no --output-o $O/$n-o.a --output-incremental=no --strip-ir --strip-metadata --experimental --trim $T/test/trimming/juliac-buildscript.jl $2 --output-exe true > $O/$n.build 2>&1
  echo "build exit $?, refused calls: $(grep -c '^Verifier error' $O/$n.build)" > $O/$n.out
  CFG="$J --startup-file=no -e include(joinpath(Sys.BINDIR,Base.DATAROOTDIR,\"julia\",\"julia-config.jl\")) --"
  [ -f $O/$n-o.a ] && cc -o $O/$n -Wl,--whole-archive $O/$n-o.a -Wl,--no-whole-archive -lm $($CFG --ldflags --ldlibs) -ljulia-internal >> $O/$n.build 2>&1
  [ -x $O/$n ] && { (cd $O; ./$n arg1 arg2) 2>&1 | sed "s|$O|<dir>|; s|$T|<julia>|g"; echo "exit ${PIPESTATUS[0]}"; stat -c 'size %s' $O/$n; } >> $O/$n.out
  grep '^Verifier error' $O/$n.build | sed 's/%[0-9]*/%/g' | sort >> $O/$n.out; }
export -f one; export R TMPDIR
rm -rf $TMPDIR/plain-base $TMPDIR/plain-stage
for s in base stage; do for p in $R/wt/err-julia/test/trimming/hello.jl $R/wt/err-julia/test/trimming/trimmability.jl $EH/plain/error.jl $EH/plain/handler.jl; do echo $s $p; done; done | xargs -P 8 -L 1 bash -c 'one $0 $1'
for s in base stage; do T=$R/wt/ops-julia2; [ $s = stage ] && T=$R/wt/err-julia; (cd $TMPDIR; $T/julia --startup-file=no $EH/plain/session.jl > plain-$s/session.out 2>&1); done
{ hostname; for n in hello trimmability error handler session; do cmp -s $TMPDIR/plain-base/$n.out $TMPDIR/plain-stage/$n.out && echo "$n: the same" || { echo "$n: differs"; diff $TMPDIR/plain-base/$n.out $TMPDIR/plain-stage/$n.out | head -20; }; echo "--- $n, the stage"; head -30 $TMPDIR/plain-stage/$n.out | cut -c1-300; done; } > $EH/logs/plain.log
