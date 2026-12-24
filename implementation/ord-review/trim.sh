#!/bin/bash
# trimprog.jl as a trimmed binary (--trim=safe) on the three trees: verifier errors, output against the session's.   onnode.sh -c 6 -m 30G -t 30:00 -- bash <this>
source "$(dirname "$0")/common.sh"
one() { tree $1; L=$T/usr/lib; [ -e $L/julia/sys.so ] || L=$T/lib; w=$W/trim-$1; rm -rf $w; mkdir -p $w; o=$w/o.a; D=$T/test/trimming/juliac-buildscript.jl; [ -e $D ] || D=$T/contrib/juliac/juliac-buildscript.jl
  $T/julia -t 1 -J $L/julia/sys.so --startup-file=no --output-o $o --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $D $H/trimprog.jl --output-exe true > $w/build 2>&1; rc=$?
  echo "$1 build exit $rc, verifier errors $(grep -c '^Error #' $w/build), warnings $(grep -c '^Warning #' $w/build), object $(stat -c %s $o)"; [ -s $o ] || { tail -5 $w/build; return; }
  f=$($T/julia --startup-file=no $T/usr/share/julia/julia-config.jl --ldflags --ldlibs)
  cc -o $w/exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$L -L$L/julia -Wl,-rpath,$L -Wl,-rpath,$L/julia $(eval echo $f) -ljulia-internal > $w/link 2>&1 || { tail -3 $w/link; return; }
  $w/exe > $w/out 2> $w/err; x=$?; $J -e 'include(ARGS[1]); prog()' $H/trimprog.jl > $w/ses 2>&1; echo "$1 run exit $x: $(tr '\n' ' ' < $w/out)| session: $(tr '\n' ' ' < $w/ses)"; }
for t in base stage vanilla; do one $t > $W/trim-$t.res 2>&1 & done; wait; { header; cat $W/trim-{base,stage,vanilla}.res; } > $H/logs/trim.log
