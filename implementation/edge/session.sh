#!/bin/bash
# the target session (probes/session.jl: ../whole's, and a last input that says which image of checks it loaded) typed at a real prompt, in the arm STAGE, ENGINE, run <n>:
# logs/<SET>/<arm>-<n>.{log,txt,md5}. Called by sessions.sh
source "$(dirname "$0")/common.sh"; n=$1; L=$AH/logs/${SET:-session}; mkdir -p $L; D=$TMPDIR/session-${DSET:+$DSET-}$ARM-$n; rm -rf $D; mkdir -p $D/p/s $D/p/sample; cp $W/whole-root/work/*.csv $D/p/; cd $D/p
C=${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks; for k in $(seq 600); do ls $C/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done
{ header; python3 -I $I/sch/prompt.py --log $D/out.txt --tsv $D/out.tsv $I/join/probes/session.jl -- $J --banner=no --history-file=no --project=$WORK 2>&1 > /dev/null; cat $D/out.tsv; stat -c 'SIZE %s %n' quick small; grep -a "^CHECKS" $D/out.txt | tail -1; echo "store ${JULIA_SESSION_STORE:-on}, images of checks in the depot: $(ls $C/*.so 2>/dev/null | wc -l)"; } > $L/$ARM-$n.log 2>&1
cp $D/out.txt $L/$ARM-$n.txt
for f in s/hist.png s/fit.png hist.png fit.png; do [ -f $f ] && md5sum $f; done > $L/$ARM-$n.md5
if [ -f small ]; then for k in $(seq 5); do for p in small quick; do s=$(date +%s%N); ./$p visit2.csv > /dev/null; echo "RUN $p $(( ($(date +%s%N) - s) / 1000 ))"; done; done >> $L/$ARM-$n.log; md5sum hist.png fit.png | sed 's/$/ (trimmed or quick)/' >> $L/$ARM-$n.md5; fi
echo "$ARM $n errors $(grep -ac ERROR $L/$ARM-$n.txt) $(grep "^CHECKS" $L/$ARM-$n.log)"; rm -rf $D/p/quick* $D/p/small*
