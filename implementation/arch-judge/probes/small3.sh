#!/bin/bash
# small3.sh: the prompt with the call boxed (J1), against the same inputs started the same way without the patch.
#   tools-local/onnode.sh -c 4 -m 16G -t 10:00 -- bash <this>
source "$(dirname "$0")/env.sh"; L=$P/logs; mkdir -p $T/work; cd $T/work
for v in boxed control; do
  if [ $v = boxed ]; then E="include(\"$P/repl-boxed-patch.jl\")"; else E="nothing"; fi
  for i in 1 2 3; do rm -f $T/repl-$v.trace; JULIA_DEPOT_PATH=$PLAIN_DEPOT python3 $D/prompt.py --log $T/repl-$v.txt --tsv $T/repl-$v.tsv --trace $T/repl-$v.trace $P/repl-inputs.jl -- \
    $JV --startup-file=no --banner=no --history-file=no --trace-compile=$T/repl-$v.trace --trace-compile-timing -i -e "$E" > /dev/null 2> $T/repl-$v.err; done
  { head_of; echo "## plain v1.13.2, repl-inputs.jl, $v, third run: seconds per input, instances compiled"; cut -f1-4 $T/repl-$v.tsv; echo "## what was compiled"; cat $T/repl-$v.trace; grep -n ERROR -A6 $T/repl-$v.txt | head -20; } > $L/repl-$v.log 2>&1
done
