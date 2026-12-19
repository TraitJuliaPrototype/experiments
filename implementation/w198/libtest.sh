#!/bin/bash
# w198 (W-198, E-642): the library's test file basetraits.jl of wt/w198-tw (its new testset of open issue 314) run with a
# julia tree and a library tree; logs/libtest-<label>.log
#     tools-local/onnode.sh -c 4 -m 8G -t 0:20:00 -- bash <this> <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w198-depot-probe-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/libtest-$label.log
echo "# libtest $label $(date -Is) $(hostname) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') library ${LIB#$R/} $(git -C $LIB log -1 --format=%h) | test file wt/w198-tw $(git -C $R/wt/w198-tw log -1 --format=%h) test/basetraits.jl" > $L
timeout 900 nice -n 10 $J -t 1 --startup-file=no --project=$LIB -e 'using Test; @testset "basetraits" begin; include(ARGS[1]); end' $R/wt/w198-tw/test/basetraits.jl >> $L 2>&1
echo "exit $?" >> $L
grep -E "^(Test Summary|basetraits|Equatable|exit)|Error|Fail" $L | head -20
