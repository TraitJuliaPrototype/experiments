#!/bin/bash
# w197-review: session probes (prog/boxsession.jl) on one julia tree and one library tree. Log: logs/sessions-<label>.log
#     tools-local/onnode.sh -c 4 -m 16G -t 0:20:00 -- bash <this> <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w197-review-depot/checks-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/sessions-$label.log
echo "# sessions $label $(date -Is) $(hostname) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
nice -n 10 timeout 600 $J --startup-file=no --project=$LIB $H/prog/boxsession.jl 2>&1 | cut -c1-1000 >> $L
echo "exit $?" >> $L
cat $L
