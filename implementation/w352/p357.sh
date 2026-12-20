#!/bin/bash
# w352 (finding 357, E-707): prog/p357.jl on one julia tree: the live cache entries of a method at a set with an
# unspecialized argument, and what each call returns. Log: logs/p357-<label>.log
#     tools-local/onnode.sh -c 4 -t 0:20:00 -- bash <this> <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; L=$H/logs/p357-$label.log
export JULIA_DEPOT_PATH=$R/wt/w352-depot/session-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
echo "# p357 $label $(date -Is) $(hostname) | julia ${T#$R/} built $($T/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
timeout 300 nice -n 10 $T/julia --startup-file=no --project=$LIB $H/prog/p357.jl 2>&1 | grep -E '^p357|ERROR' | cut -c1-600 >> $L
echo "  exit ${PIPESTATUS[0]}" >> $L
cat $L
