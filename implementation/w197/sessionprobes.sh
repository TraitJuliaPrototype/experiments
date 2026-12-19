#!/bin/bash
# w197 (W-197, E-635): prog/sessionprobes.jl with and without the library; logs/sessionprobes-<label>.log
#     tools-local/onnode.sh -c 2 -m 8G -t 0:15:00 -- bash <this> <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w197-depot-probe-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/sessionprobes-$label.log
echo "# sessionprobes $label $(date -Is) $(hostname) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
for l in 1 0; do
  LOAD_LIBRARY=$l timeout 600 nice -n 10 $J -t 1 --startup-file=no --project=$LIB $H/prog/sessionprobes.jl >> $L 2>&1
  echo "exit $? (LOAD_LIBRARY=$l)" >> $L
done
cat $L
