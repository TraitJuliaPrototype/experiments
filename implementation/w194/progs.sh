#!/bin/bash
# W-194 (the predicate's table, end to end): the programs of prog/ as trimmed builds (the n99 driver) on a julia tree,
# with the queue's report of named instances (JULIA_NAMED_INSTANCES_REPORT=1): the verifier's errors, the report's lines
# and, where built, the binary against the program run in a session. Each build under `timeout` (600 s).
#     tools-local/onnode.sh -c 4 -m 16G -t 1:00:00 -- bash <this> <label> <julia tree> [prog ...]   (default nsi alt tt8 tt)
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; shift 2; J=$T/julia
export JULIA_NAMED_INSTANCES_REPORT=1
L=$H/logs/progs-$label.log
echo "# progs $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $T log -1 --format=%h)" > $L
for p in ${@:-nsi alt tt8 tt}; do
  D=$(mktemp -d); o=$D/$p-o.a; s=$(date +%s)
  nice -n 10 timeout -s KILL 600 $J -J $T/usr/lib/julia/sys.so --startup-file=no --history-file=no --output-o $o \
    --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $T/test/trimming/juliac-buildscript.jl \
    $H/prog/$p.jl --output-exe true > $D/build.log 2>&1; rc=$?
  cp $D/build.log $H/logs/progs-$label-$p.build.log
  echo "$p: build exit $rc ($(( $(date +%s) - s )) s); verifier errors $(grep -cE '^(Verifier error|Error) #' $D/build.log); $(grep -E '^named instances:' $D/build.log | awk '{n+=$3; f+=$5; l+=$8} END {print "named " n+0 ", followed " f+0 ", left " l+0}')" >> $L
  grep -E "^(Verifier error|Error) #|^  left:" $D/build.log | cut -c1-200 | sed 's/^/    /' >> $L
  if [ $rc = 0 ] && [ -f $o ]; then
    flags=$($J --startup-file=no $T/usr/share/julia/julia-config.jl --ldflags --ldlibs)
    cc -o $D/$p -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$T/usr/lib -L$T/usr/lib/julia \
      -Wl,-rpath,$T/usr/lib -Wl,-rpath,$T/usr/lib/julia $flags -ljulia-internal >> $L 2>&1
    b=$(timeout 60 $D/$p a b c 2>&1); brc=$?
    ses=$(JULIA_NAMED_INSTANCES_REPORT= $J --startup-file=no -e "include(\"$H/prog/$p.jl\"); exit(main([\"a\", \"b\", \"c\"]))" 2>&1)
    echo "    binary exit $brc \"$b\"; session \"$ses\"; $([ "$b" = "$ses" ] && echo equal || echo DIFFERENT)" >> $L
  fi
  rm -rf $D
done
cat $L
