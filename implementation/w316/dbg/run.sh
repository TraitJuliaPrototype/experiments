#!/bin/bash
# w316: the cache probe (dbg/field3.jl): the method cache's entries for `Place` after a member's check failed, on one
# julia tree and library tree; logs/dbg-field3-<label>.log.
#     tools-local/onnode.sh -c 2 -m 8G -t 0:10:00 -- bash <this> <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")/.." && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w316-depot/ways-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_MEMBER_CHECKS_REPORT=1
L=$H/logs/dbg-field3-$label.log
echo "# field3 $label $(date -Is) $(hostname) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
timeout 300 $J --startup-file=no --project=$LIB $H/dbg/field3.jl 2>&1 | cut -c1-600 >> $L
cat $L
