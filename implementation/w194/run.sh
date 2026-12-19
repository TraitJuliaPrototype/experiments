#!/bin/bash
# W-194 (E-619 to E-621): the stage's probes, gates and Base's tests on a julia tree. Each run's log under logs/.
#     tools-local/onnode.sh -c 4 -m 16G -t 1:00:00 -- bash <this> <label> <julia tree> <what ...>
# what:
#   shapes   probe_shapes.jl: every shape plainly and as a trimmed build's queue (E-619, p1)
#   gates    the stage's gates n119 to n121 (../gates/)
#   tt8      prog/tt8.jl as a trimmed build (the n99 driver), its verifier and, if built, its binary against a session
#            (E-619, p3)
#   pred     the predicate's probe table (E-619, p4, p5): predicate.jl (each condition of follow_named_instance), the
#            shapes nsi and alt end to end (each instance listed with whether it has code), image_contents.jl
#   base     Base's subtype, core, ambiguous, worlds (../e262_suites.sh), Compiler/inline and Compiler/inference, one
#            file at a time, each under `timeout` (TLIMIT s, default 1200); detect_ambiguities(Base) (E-621). The job's
#            memory limit (-m) bounds them.
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; shift 2; J=$T/julia
rev() { git -C $T log -1 --format=%h; }
hdr() { echo "# $1 $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $2 $(rev)$(git -C $T diff --quiet 2>/dev/null || echo +dirty)"; }
for what in "$@"; do
  case $what in
    shapes)
      L=$H/logs/shapes-$label.log
      nice -n 10 $J --startup-file=no $H/probe_shapes.jl $label > $L 2>&1; cat $L ;;
    pred)
      L=$H/logs/pred-$label.log; hdr pred ${T#$R/} > $L
      nice -n 10 $J --startup-file=no $H/predicate.jl >> $L 2>&1; echo "predicate.jl exit $?" >> $L
      nice -n 10 $J --startup-file=no $H/probe_shapes.jl $label-pred nsi alt len mutual >> $L 2>&1
      nice -n 10 $J --startup-file=no $H/image_contents.jl >> $L 2>&1
      cat $L ;;
    gates)
      L=$H/logs/gates-$label.log; hdr gates ${T#$R/} > $L
      for g in n119_named_recursion_ends n120_named_recursion_image n121_named_recursion_trim; do
        s=$(date +%s); out=$(nice -n 10 $J --startup-file=no $H/../gates/$g.jl 2>&1); rc=$?
        { [ $rc = 0 ] && echo "PASS $g ($(( $(date +%s) - s )) s)" || echo "FAIL $g (exit $rc, $(( $(date +%s) - s )) s)"; echo "$out" | tail -25 | sed 's/^/    /'; } >> $L
      done
      grep -E "^(PASS|FAIL)" $L ;;
    tt8)
      L=$H/logs/tt8-$label.log; hdr tt8 ${T#$R/} > $L
      D=$(mktemp -d); o=$D/tt8-o.a; s=$(date +%s)
      nice -n 10 timeout -s KILL 600 $J -J $T/usr/lib/julia/sys.so --startup-file=no --history-file=no --output-o $o \
        --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $T/test/trimming/juliac-buildscript.jl \
        $H/prog/tt8.jl --output-exe true > $D/build.log 2>&1; rc=$?
      echo "build exit $rc ($(( $(date +%s) - s )) s); verifier errors $(grep -cE '^(Verifier error|Error) #' $D/build.log)" >> $L
      grep -E "^(Verifier error|Error) #" $D/build.log | cut -c1-220 | sed 's/^/    /' >> $L
      if [ $rc = 0 ] && [ -f $o ]; then
        flags=$($J --startup-file=no $T/usr/share/julia/julia-config.jl --ldflags --ldlibs)
        cc -o $D/tt8 -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$T/usr/lib -L$T/usr/lib/julia \
          -Wl,-rpath,$T/usr/lib -Wl,-rpath,$T/usr/lib/julia $flags -ljulia-internal >> $L 2>&1
        b=$(timeout 60 $D/tt8 a b c 2>&1); echo "binary: exit $? \"$b\"" >> $L
      fi
      ses=$($J --startup-file=no -e "include(\"$H/prog/tt8.jl\"); exit(main([\"a\", \"b\", \"c\"]))" 2>&1); echo "session: \"$ses\"" >> $L
      rm -rf $D; cat $L ;;
    base)
      L=$H/logs/base-$label.log; hdr base ${T#$R/} > $L
      for t in subtype core ambiguous worlds Compiler/inline Compiler/inference; do
        f=$H/logs/base-$label-$(echo $t | tr / _).log; s=$(date +%s)
        nice -n 10 timeout -s KILL ${TLIMIT:-1200} $J --startup-file=no -e "Base.runtests([\"$t\"]; ncores=1)" > $f 2>&1; rc=$?
        echo "$t | exit $rc | $(( $(date +%s) - s )) s | $(grep -E 'SUCCESS|FAILURE' $f | tail -1 | tr -s ' ') | $(grep -A3 -E '^Test Summary' $f | tail -2 | tr -s ' ' | tr '\n' ' ')" >> $L
      done
      echo "detect_ambiguities(Base): $(nice -n 10 timeout 1200 $J --startup-file=no -e 'using Test; println(length(Test.detect_ambiguities(Base)))' 2>&1 | tail -1)" >> $L
      cat $L ;;
  esac
done
