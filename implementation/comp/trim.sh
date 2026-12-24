#!/bin/bash
# comp (c): the program as a trimmed binary in each arm: errors, what is left to dispatch, output against the session's, time and size.
#   tools-local/onnode.sh -c 12 -m 60G -t 40:00 -- bash <this> [arm…]        PROG: another program (default plain/prog.jl)
source "$(dirname "$0")/common.sh"; python3 $H/setup.py $WORK $LIB; PROG=${PROG:-$H/plain/prog.jl}; n=$(basename $PROG .jl); ARMS=${*:-typed plain vanilla}
one() { set -e; arm $1; T=$JT; [ $1 = vanilla ] && T=$JV; L=$T/usr/lib; [ -e $L/julia/sys.so ] || L=$T/lib; w=$WORK/trim-$n-$1; rm -rf $w; mkdir -p $w; o=$w/o.a
  D=$T/test/trimming/juliac-buildscript.jl; [ -e $D ] || D=$T/contrib/juliac/juliac-buildscript.jl
  X="$T/julia -t 1 -J $L/julia/sys.so --startup-file=no --history-file=no --project=$PROJ"
  $X -e "using Lab" > $w/precompile 2>&1 || true
  s=$(date +%s.%N); set +e; $X --output-o $o --output-incremental=no --strip-ir --strip-metadata --experimental --trim=${TRIM:-safe} $D $PROG --output-exe true > $w/build 2>&1; rc=$?
  e=$(date +%s.%N); errs=$(grep -c "^Error #" $w/build); echo "BUILD	$1	$n	exit $rc	verifier errors $errs	warnings $(grep -c "^Warning #" $w/build)	$(echo "$e - $s" | bc | cut -c1-5) s"
  [ -s $o ] || return; f=$($T/julia --startup-file=no $T/usr/share/julia/julia-config.jl --ldflags --ldlibs)
  cc -o $w/exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$L -L$L/julia -Wl,-rpath,$L -Wl,-rpath,$L/julia $(eval echo $f) -ljulia-internal > $w/link 2>&1 || { echo "LINK failed $1"; tail -3 $w/link; return; }
  $w/exe > $w/out 2> $w/err; x=$?; $T/julia --startup-file=no --project=$PROJ -e 'include(ARGS[1]); exit(main(String[]))' $PROG > $w/session 2> $w/session.err
  echo "RUN	$1	$n	exit $x	output $(cmp -s $w/out $w/session && echo equal || echo differs)	size $(stat -c %s $w/exe)	run $(s=$(date +%s%N); for i in 1 2 3 4 5; do $w/exe > /dev/null 2>&1; done; e=$(date +%s%N); echo $(( (e - s) / 5000000 ))) ms"; }
for a in $ARMS; do one $a > $WORK/trim-$n-$a.res 2>&1 & done; wait
p=$WORK/trim-$n-plain/session; t=$WORK/trim-$n-typed/out; [ -s $p ] && [ -s $t ] && echo "RUN	typed	$n	the typed binary's output against the plain session's: $(cmp -s $t $p && echo equal || echo differs)" >> $WORK/trim-$n-typed.res
{ header; cat $(for a in $ARMS; do echo $WORK/trim-$n-$a.res; done); for a in $ARMS; do echo "=== $a"; head -c 200000 $WORK/trim-$n-$a/build; done; } > $LOGS/trim-$n.log; grep "^BUILD\|^RUN\|^LINK" $LOGS/trim-$n.log
