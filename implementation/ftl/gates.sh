#!/bin/bash
# FT-L: gates on the stage's trees, with the stage's gates (wt/ftl-root/experiments, branch ftl).
#     tools-local/onnode.sh -c 8 -- bash experiments/implementation/ftl/gates.sh <label> [pattern…]
# JT (default wt/ftl-julia), LIB (default wt/ftl-tw). No pattern: every gate in force and every stage gate.
R=$(cd "$(dirname "$0")/../../.." && pwd); label=$1; shift
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
JT=$R/${JT:-wt/ftl-julia}; LIB=$R/${LIB:-wt/ftl-tw}
L=$R/experiments/implementation/ftl/logs/gates-$label.log
echo "# $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $(git -C $JT log -1 --format=%h) $(git -C $LIB log -1 --format=%h) gates $(git -C $R/wt/ftl-root/experiments log -1 --format=%h)" > $L
if [ $# = 0 ]; then
  TW_ROOT=$R/wt/ftl-root LIB=$LIB bash $R/wt/ftl-root/experiments/implementation/gates/run_all.sh $JT >> $L 2>&1
else
  for p in "$@"; do TW_ROOT=$R/wt/ftl-root LIB=$LIB bash $R/wt/ftl-root/experiments/implementation/gates/run_all.sh $JT "$p" >> $L 2>&1; done
fi
grep -E "^(PASS|FAIL|gates:|stage gates:)" $L | tr '\n' ' ' | sed 's/PASS [^ ]* //g'; echo
