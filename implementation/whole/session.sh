#!/bin/bash
# the target session (probes/session.jl, ../sc2/sessions/schema.jl) typed at a real prompt, in the arm STAGE, ENGINE, run <n>: logs/session/<arm>-<n>.tsv, .txt.
#     [STAGE=base] [ENGINE=on] tools-local/onnode.sh -c 4 -m 30G -t 40:00 -- bash <this> <n>
# SET=<directory in logs/>: another set of sessions (times.py reads it too)
# TRACE=1: the session with --trace-compile, its compiled instances classified before the builds (probes/classify.jl): <arm>-compiled.tsv
source "$(dirname "$0")/common.sh"; n=$1; [ -n "$AHEAD" ] && ARM=$ARM-ahead; L=$AH/logs/${SET:-session}; mkdir -p $L; D=$TMPDIR/session-$ARM-$n; rm -rf $D; mkdir -p $D/p/s $D/p/sample; cp $WORK/*.csv $D/p/; cd $D/p
IN=$AH/probes/session.jl; T=(); [ -n "$TRACE" ] && { IN=$AH/probes/session-traced.jl; export CLASSIFY=$AH/probes/classify.jl TRACEFILE=$D/trace OUTTSV=$L/$ARM-compiled.tsv; T=(--trace-compile=$D/trace); n=trace; }
# AHEAD=1: with the proxy package probes/Ahead loaded first
[ -n "$AHEAD" ] && { sed 's/^using TraitWorld,/using Ahead, TraitWorld,/' $IN > $D/inputs.jl; IN=$D/inputs.jl; export JULIA_LOAD_PATH="@:$AH/probes:@stdlib"; }
{ header; python3 -I $I/sch/prompt.py --log $D/out.txt --tsv $D/out.tsv ${TRACE:+--trace $D/trace} $IN -- $J "${T[@]}" --banner=no --history-file=no --project=$WORK 2>&1 > /dev/null; cat $D/out.tsv; stat -c 'SIZE %s %n' quick small; } > $L/$ARM-$n.log 2>&1
cp $D/out.txt $L/$ARM-$n.txt
for f in s/hist.png s/fit.png hist.png fit.png; do [ -f $f ] && md5sum $f; done > $L/$ARM-$n.md5
if [ -f small ]; then for k in $(seq 5); do for p in small quick; do s=$(date +%s%N); ./$p visit2.csv > /dev/null; echo "RUN $p $(( ($(date +%s%N) - s) / 1000 ))"; done; done >> $L/$ARM-$n.log; md5sum hist.png fit.png | sed 's/$/ (trimmed or quick)/' >> $L/$ARM-$n.md5; fi
# KEEPBIN=1: the trimmed binary stays, for its size (size.sh)
[ -n "$KEEPBIN" ] && cp $D/p/small $TMPDIR/small-$ARM
grep -c ERROR $L/$ARM-$n.txt; rm -rf $D/p/quick* $D/p/small*
