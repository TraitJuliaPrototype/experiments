#!/bin/bash
H=$(cd "$(dirname "$0")/.." && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
T=$R/$1; LIB=$R/$2; L=$H/logs/thunk-$3.log
export JULIA_DEPOT_PATH=$R/wt/w336b-depot/session-dbg:$R/.julia-depot: JULIA_PKG_OFFLINE=true
echo "# thunk $3 $(date -Is) $(hostname) | julia ${T#$R/} built $($T/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
for w in ${WAYS:-loop loopnoinline func plain}; do
  JULIA_MEMBER_CHECKS_REPORT=${REP:-1} timeout 300 nice -n 10 $T/julia --startup-file=no --project=$LIB $H/dbg/thunk.jl $w 2>&1 | cut -c1-600 >> $L
done
cat $L
