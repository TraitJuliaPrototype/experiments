#!/bin/bash
# PART=programs or packages: that part alone. comp's question "what builds ahead" on several builds, one process each, a time limit: logs/ahead-<julia>-<library>.log      tools-local/onnode.sh -c 16 -m 180G -t 1:00:00 -- bash <this> <julia tree>:<library tree>…
HH=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound/wt
for x in "$@"; do ( j=${x%:*} l=${x#*:}; export LIB=$W/$l JT=$W/$j WORK=$W/join-tmp/ah-$j-$l DB=$W/join-depot/ah-$j-$l LOGS=$W/join-tmp/ah-$j-$l; mkdir -p $WORK $DB
  source $HH/../comp/common.sh; python3 $HH/../comp/setup.py $WORK $LIB > /dev/null; arm typed; o=$HH/logs/ahead${PART:+-$PART}-$j-$l.log; export PARTS=${PART:-packages programs}; { header; $J --project=$PROJ -e 'using Lab' > /dev/null 2>&1; timeout ${LIMIT:-600} $J --project=$PROJ ${PROBE:-$HH/probes/ahead_each.jl} 2>&1; echo "exit $?"; } > $o.all
  { head -1 $o.all; grep "^TOOK\|^AHEAD\|^PROGRAM\|^ERROR\|^exit" $o.all; echo "questions $(grep -c ^ASK $o.all); the last:"; grep "^ASK" $o.all | tail -n 1; } | cut -c1-400 > $o; rm $o.all ) & done; wait
