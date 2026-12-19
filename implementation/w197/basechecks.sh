#!/bin/bash
# w197 (W-197, E-635): basechecks.jl in a session, plainly and after the build script's replacements; logs/basechecks-<label>.log
#     tools-local/onnode.sh -c 4 -m 8G -t 0:20:00 -- bash <this> <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w197-depot-probe-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/basechecks-$label.log
echo "# basechecks $label $(date -Is) $(hostname) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
for b in 0 1; do
  echo "== BUILD_CHECKS=$b" >> $L
  BUILD_CHECKS=$b JULIA_MEMBER_CHECKS_REPORT=1 timeout 600 nice -n 10 $J -t 1 --startup-file=no --project=$LIB $H/basechecks.jl >> $L 2>&1
  echo "exit $?" >> $L
done
cat $L
