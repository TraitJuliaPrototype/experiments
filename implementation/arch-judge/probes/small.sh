#!/bin/bash
# small.sh: J1 and J2 on plain v1.13.2, J3 on next.   tools-local/onnode.sh -c 4 -m 16G -t 20:00 -- bash <this>
source "$(dirname "$0")/env.sh"; L=$P/logs; mkdir -p $T/work; cd $T/work
{ head_of
echo "## J2: jit.jl, plain, twice"; for i in 1 2; do JULIA_DEPOT_PATH=$PLAIN_DEPOT $JV --startup-file=no $P/jit.jl; done
echo "## J2: jit.jl, next, once";  JULIA_DEPOT_PATH=$NEXT_DEPOT $JN --startup-file=no $P/jit.jl
} > $L/jit.log 2>&1
for v in inputs; do
  rm -f $T/repl-$v.trace
  for i in 1 2; do rm -f $T/repl-$v.trace; JULIA_DEPOT_PATH=$PLAIN_DEPOT python3 $D/prompt.py --log $T/repl-$v.txt --tsv $T/repl-$v.tsv --trace $T/repl-$v.trace $P/repl-$v.jl -- \
    $JV --startup-file=no --banner=no --history-file=no --trace-compile=$T/repl-$v.trace --trace-compile-timing > /dev/null 2> $T/repl-$v.err; done
  { head_of; echo "## plain v1.13.2, repl-$v.jl, second run: seconds per input, instances compiled"; cut -f1-4 $T/repl-$v.tsv; echo "## what was compiled"; cat $T/repl-$v.trace; } > $L/repl-$v.log 2>&1
done
