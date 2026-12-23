#!/bin/bash
# m391: prog/stale.jl over builds.   [BUILDS="vanilla next fix" K=3 N=200 AFTER=400] stale.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; echo "# stale ${N:-200} ${AFTER:-400} | $(date -Is) $(hostname)" | tee -a $log
for b in ${BUILDS:-vanilla next fix}; do echo "# $b: $($(tree $b)/julia -e 'print(Base.GIT_VERSION_INFO.commit_short)')" | tee -a $log; for k in $(seq ${K:-3}); do
  o=$(env $(envof $b) timeout -k 5 ${LIMIT:-300} $(tree $b)/julia --startup-file=no -t 1,0 $H/prog/stale.jl ${N:-200} ${AFTER:-400} 2>&1); rc=$?
  echo "$b $k: exit $rc: $(echo "$o" | grep -aE 'stale:|rror|signal' | head -3 | cut -c1-400 | tr '\n' ' ')" | tee -a $log; done; done
