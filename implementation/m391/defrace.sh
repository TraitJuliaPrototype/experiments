#!/bin/bash
# m391 (E-846, a control with no interrupt): prog/defrace.jl.   [BUILDS="next fix" K=3 WHAT="define global compile idle"] defrace.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; echo "# defrace | $(date -Is) $(hostname)" | tee -a $log
for b in ${BUILDS:-next fix}; do warm $b; echo "# $b: $($(tree $b)/julia -e 'print(Base.GIT_VERSION_INFO.commit_short)')" | tee -a $log
  for w in ${WHAT:-define global compile idle}; do for k in $(seq ${K:-3}); do echo "$b $k $(env $(envof $b) timeout -k 5 100 $(tree $b)/julia -t 4,0 --startup-file=no $H/prog/defrace.jl 10 $w 2>&1 | grep -a "defrace\|rror" | head -2 | cut -c1-250)" & done; wait; done; done | tee -a $log
