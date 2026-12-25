#!/bin/bash
# session-boxed.sh (J1 on the target): the target session at a real prompt on `next`, with the prompt's hand-over boxed
# (repl-boxed-patch.jl, upstream's PR 64004 in six lines) against the same session started the same way without it.
# Three runs each, by turns; wall seconds per input.   tools-local/onnode.sh -c 4 -m 24G -t 20:00 -- bash <this>
source "$(dirname "$0")/env.sh"; L=$P/logs; mkdir -p $T/sess; cd $T/sess; cp -n $WORK/*.csv . 2>/dev/null
run() { local v=$1 i=$2 E=nothing; [ $v = boxed ] && E="include(\"$P/repl-boxed-patch.jl\")"; rm -f $T/sess-$v-$i.trace
  JULIA_DEPOT_PATH=$NEXT_DEPOT python3 $D/prompt.py --log $T/sess-$v-$i.txt --tsv $T/sess-$v-$i.tsv --trace $T/sess-$v-$i.trace $D/session-next.jl -- \
    $JN --startup-file=no --project=$WORK --banner=no --history-file=no --trace-compile=$T/sess-$v-$i.trace --trace-compile-timing -i -e "$E" > /dev/null 2> $T/sess-$v-$i.err; }
{ head_of; run control 0; for i in 1 2 3; do run control $i; run boxed $i; done; head_of
  python3 - $T <<'PY'
import sys, csv, statistics
T = sys.argv[1]
def rd(v, i):
    rows = list(csv.reader(open(f"{T}/sess-{v}-{i}.tsv"), delimiter="\t"))[1:]
    return [(r[0], float(r[1]), r[3]) for r in rows]
def ntrace(v, i):
    try: return sum(1 for l in open(f"{T}/sess-{v}-{i}.trace") if l.startswith("#=") or l.startswith("precompile"))
    except OSError: return -1
c = [rd("control", i) for i in (1, 2, 3)]; b = [rd("boxed", i) for i in (1, 2, 3)]
print("input\tcontrol, median of 3, s\tboxed\tstatus")
for k in range(len(c[0])):
    print(f"{c[0][k][0]}\t{statistics.median(r[k][1] for r in c):.3f}\t{statistics.median(r[k][1] for r in b):.3f}\t{c[0][k][2]} {b[0][k][2]}")
sc = [sum(x[1] for x in r[1:]) for r in c]; sb = [sum(x[1] for x in r[1:]) for r in b]
print("sum of the inputs after the start, each run: control", [round(x, 2) for x in sc], "boxed", [round(x, 2) for x in sb])
print("lines of --trace-compile, each run: control", [ntrace("control", i) for i in (1, 2, 3)], "boxed", [ntrace("boxed", i) for i in (1, 2, 3)])
PY
  echo "## errors in the boxed session's text:"; grep -c ERROR $T/sess-boxed-3.txt; grep -c ERROR $T/sess-control-3.txt; } > $L/session-boxed.log 2>&1
