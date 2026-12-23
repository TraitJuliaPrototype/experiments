#!/bin/bash
# m391: the gates of this stage over builds, each with a limit; N times.   [BUILDS="next fix" N=1 GATES="n203 n204 n205"] gates.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; echo "# gates | $(date -Is) $(hostname)" >> $log
for b in ${BUILDS:-next fix}; do echo "# $b: $($(tree $b)/julia -e 'print(Base.GIT_VERSION_INFO.commit_short)')" >> $log
 for g in ${GATES:-n203 n204 n205}; do f=$(ls $H/../gates/${g}_*.jl); p=$H/..; grep -q '^# project: TraitWorld' $f && p=$R/TraitWorld
  for k in $(seq ${N:-1}); do o=$(env JULIA_DEPOT_PATH=$R/wt/m391-depot/b-$b:$R/.julia-depot: timeout -k 5 ${LIMIT:-120} $(tree $b)/julia --startup-file=no --project=$p $f 2>&1); rc=$?
   echo "$b $g $k: exit $rc: $(echo "$o" | grep -aE 'ERROR|OK|rror:' | head -2 | cut -c1-300 | tr '\n' ' ')" | tee -a $log; done; done; done
