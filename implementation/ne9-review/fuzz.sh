#!/bin/bash
# ne9-review: fuzz.jl in P parts at each library: tools-local/onnode.sh -c 16 -m 60G -t 40:00 -- bash …/fuzz.sh <label>
RH=$(cd "$(dirname "$0")" && pwd); W=$(cd "$RH/../../.." && pwd); label=$1; P=${P:-8}
for l in ${LIBS:-ne9-tw ne8b-tw}; do for p in $(seq $P); do ( export LIB=$W/$l; source $RH/common.sh; cd $RH
  { header; timeout 1700 $J --project=$LIB fuzz.jl $p $P; echo "exit $?"; } > logs/fuzz-$label-$l-$p.log 2>&1 ) & done; done; wait
for l in ${LIBS:-ne9-tw ne8b-tw}; do { head -1 $RH/logs/fuzz-$label-$l-1.log; for p in $(seq $P); do grep -v '^node' $RH/logs/fuzz-$label-$l-$p.log; done; } > $RH/logs/fuzz-$label-$l.log; rm $RH/logs/fuzz-$label-$l-[0-9]*.log; done
