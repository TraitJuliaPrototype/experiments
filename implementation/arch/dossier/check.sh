#!/bin/bash
# check.sh: the first check of the target program on `next`, with C frames.  tools-local/onnode.sh -c 4 -m 24G -t 40:00 -- bash check.sh
source "$(dirname "$0")/env.sh"; cd $W/work; O=$TMPDIR/check
{ head_of; $J -e 'using Pkg; Pkg.precompile()' 2>&1 | tail -2; echo "unsampled:"; $J $D/check.jl $O.tsv; $J $D/check.jl $O.tsv; echo "sampled:"
sampled $O $J $D/check.jl $O.tsv; split $O --steps $O.tsv
perf script -i $O.data -F comm,pid,tid,time,event,ip,sym,dso 2>/dev/null | python3 $D/window.py $O.tsv "the first check" | python3 $D/where.py --top 45; } > $D/logs/check.log 2>&1; rm -f $O.data
