#!/bin/bash
# small2.sh: a profile of trivial compiles (J2); what the first check compiles (J3). (J1's patch: small3.sh.)
#   tools-local/onnode.sh -c 4 -m 16G -t 20:00 -- bash <this>
source "$(dirname "$0")/env.sh"; L=$P/logs; mkdir -p $T/work; cd $T/work
{ head_of; echo "## plain v1.13.2, jitprof.jl: 1500 trivial functions, one at a time; user cycles by library, then by innermost symbol"
JULIA_DEPOT_PATH=$PLAIN_DEPOT perf record -o $T/jit.data -F 1999 -e cycles:u $JV --startup-file=no $P/jitprof.jl 2>&1 | tail -1
perf report -i $T/jit.data --sort dso --stdio 2>/dev/null | grep -v '^#' | grep -v '^$' | head -12
perf report -i $T/jit.data --sort dso,symbol --stdio 2>/dev/null | grep -v '^#' | grep -v '^$' | head -70; } > $L/jitprof.log 2>&1; rm -f $T/jit.data
cp $WORK/*.csv $T/work/ 2>/dev/null
{ head_of; echo "## next: dossier/check.jl with --trace-compile; what is compiled during 'the first check'"
JULIA_DEPOT_PATH=$NEXT_DEPOT $JN --startup-file=no --project=$WORK --trace-compile=$T/check.trace --trace-compile-timing $P/check-trace.jl $T/check.tsv $T/check.trace; } > $L/check-trace.log 2>&1
