#!/bin/bash
# session.sh: the target session at a real prompt, sampled by perf, once per arm after two unsampled ones (images written, files cached).
#   ARM=next|plain tools-local/onnode.sh -c 4 -m 24G -t 40:00 -- env ARM=next bash session.sh
source "$(dirname "$0")/env.sh"; cd $W/work; L=$D/logs/session-$ARM; O=$TMPDIR/session-$ARM
one() { python3 $D/prompt.py --log $O-$1.txt --tsv $O-$1.tsv $D/session-$ARM.jl -- "${@:2}" $J --banner=no --history-file=no > /dev/null 2> $O-$1.err; }
{ head_of; $J -e 'using Pkg; Pkg.precompile()' 2>&1 | tail -2; for i in 1 2; do one warm$i env; done
head_of; echo "unsampled (warm2):"; cut -f1-4 $O-warm2.tsv
one sampled perf record -k CLOCK_MONOTONIC -o $O.data -F 499 -e cycles:u --call-graph fp
split $O --steps $O-sampled.tsv --top 25; } > $L.log 2>&1; rm -f $O.data
