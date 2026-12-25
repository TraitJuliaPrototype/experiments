#!/bin/bash
# finding 915: where `using` goes: probes/using.jl, 5 processes, then 3 after the files were read, then one under strace where the node has it; logs/using-<arm>.log
source "$(dirname "$0")/common.sh"; cd $WORK
{ header; for k in 1 2 3 4 5; do echo "== run $k"; $J --project=$WORK $AH/probes/using.jl 2>&1 | if [ $k = 2 ]; then cat; else grep "USING\|READ"; fi; done; for k in 1 2 3; do echo "== the files read first, run $k"; $J --project=$WORK $AH/probes/using.jl read 2>&1 | grep "USING\|READ"; done
echo "== the REPL loads too"; $J --project=$WORK -e 't=time(); using REPL; println("REPL ", time()-t)'; strace -f -c -o $TMPDIR/strace.txt $J --project=$WORK $AH/probes/using.jl | grep USING; head -12 $TMPDIR/strace.txt; } > $AH/logs/using-$ARM.log 2>&1; cat $AH/logs/using-$ARM.log
