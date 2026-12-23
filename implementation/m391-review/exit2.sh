#!/bin/bash
# m391-review (E-871): prog/exit2.py over builds.   [BUILDS="vanilla next fix" K=2] exit2.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; head_ exit2 >> $log
for b in ${BUILDS:-vanilla next fix}; do warm $b; echo "# $b: $(rev_ $b)" >> $log
  for c in "none TERM" "sigint TERM" "init TERM" "sigint TERM,TERM" "sigint INT,TERM" "sigint TERM,QUIT" "sigint+alloc TERM" "none+alloc TERM"; do for k in $(seq ${K:-2}); do
    env $(envof $b) timeout -s KILL 60 python3 $H/prog/exit2.py $(tree $b)/julia $c 0.3 | sed "s/^/$b $k: /" | tee -a $log; done; done; done
