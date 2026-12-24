#!/bin/bash
# ops: gates by name, JOBS at a time, the engine off in the process (a gate turns it on).   [JT= LIB=] onnode.sh -c 8 -m 60G -t 1:00:00 -- bash <this> <label> <gate…>
export SETTING=off; source "$(dirname "$0")/common.sh"; l=$1; shift; o=$LOGS/gates-$l; rm -rf $o; mkdir -p $o
$J --project=$LIB -e 'using TraitWorld' > $o/load.log 2>&1
export J LIB H o
printf '%s\n' "$@" | xargs -P ${JOBS:-6} -I{} bash -c 'g=$(ls $H/../gates/{}*.jl | head -1); n=$(basename $g .jl); p="--project=$LIB"; grep -q "^# project: TraitWorld" $g || p="--project=$H/.."; s=$(date +%s); timeout ${TL:-1800} $J $p $g > $o/$n.log 2>&1 < /dev/null; echo "$n exit $? after $(( $(date +%s) - s )) s"' | tee $o/sum.txt
{ header; cat $o/sum.txt; for f in $o/*.log; do grep -q " exit 0 " <(grep "^$(basename $f .log) " $o/sum.txt) || { echo "=== $f"; tail -n ${TAIL:-60} $f; }; done; } > $LOGS/gates-$l.log
