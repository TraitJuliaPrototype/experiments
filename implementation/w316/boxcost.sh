#!/bin/bash
# w316 (E-673): prog/boxcost.jl on one julia tree and library tree, three runs in fresh processes, the load before and after.
#     tools-local/onnode.sh -c 2 -m 8G -t 0:15:00 -- bash <this> <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w316-depot/ways-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
mkdir -p $H/logs; L=$H/logs/boxcost-$label.log
echo "# boxcost $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
for k in 1 2 3; do
  echo "## run $k" >> $L
  timeout 300 $J --startup-file=no --project=$LIB $H/prog/boxcost.jl 2>&1 | cut -c1-400 >> $L
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
