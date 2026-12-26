#!/bin/bash
# demo.sh <label> <round> [side ...]: the four demonstrators' programs and comp's typed program as trimmed binaries, with this stage's compiler and with `cyclemem`'s, one side after the other
# on one node, <round> times: size, errors, output against the session, the seconds of the object. Same library on both sides. The table: logs/demo-<label>.txt
#   tools-local/onnode.sh -c 4 -m 40G -t 2:00:00 -- bash wt/memr-exp/implementation/memr/demo.sh A 2
here=$(cd "$(dirname "$0")" && pwd); label=$1; n=$2; shift 2; O=$here/logs/demo-$label.txt; : > $O
for i in $(seq $n); do for s in ${@:-memr cyclemem}; do (
  export SIDE=$s ARM=$label-$s; source $here/env.sh; export LIBRARY=$R/wt/memr-tw
  echo "=== round $i $s"; bash $M/demo.sh built > /dev/null 2>&1; grep "^#\|^[a-z]* |" $M/logs/demo-$ARM/mbuilds.txt; bash $M/comp.sh built 2>&1 | grep "^==\|^binary\|Error #" | head -5
  mkdir -p $here/logs/demo-$label-$s; cp $M/logs/demo-$ARM/mbuilds/*.build.log $here/logs/demo-$label-$s/; rm -rf $M/logs/demo-$ARM
) >> $O 2>&1; done; done; echo DONE >> $O
