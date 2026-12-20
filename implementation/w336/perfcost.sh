#!/bin/bash
# w336 (E-689): where the fix's dispatch misses spend their time: `perf record` of prog/dispatchcost.jl (with the library,
# the shape given, N=20000 first calls) on one julia tree, then the share of the runtime's functions on the member hook's
# path and of the method lookup. logs/perf-<label>-<shape>.txt
#     tools-local/onnode.sh -c 4 -m 16G -t 0:30:00 -- bash <this> <label> <julia tree> <library tree> <shape>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; shape=$4; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w336-depot/costab-$(basename $T):$R/.julia-depot: JULIA_PKG_OFFLINE=true
D=$(mktemp -d -p $R/wt/w336-depot)
O=$H/logs/perf-$label-$shape.txt
echo "# perf $label $shape $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)')" > $O
perf record -F 2999 -g -o $D/perf.data -- $J --startup-file=no --project=$LIB $H/prog/dispatchcost.jl with $shape 20000 >> $O 2>&1
perf report -i $D/perf.data --no-children --sort symbol --stdio 2>/dev/null | grep -E '^ +[0-9]' | head -40 >> $O
echo "## inclusive (children)" >> $O
perf report -i $D/perf.data --children --sort symbol --stdio 2>/dev/null | grep -E '^ +[0-9]' | grep -E 'member_hook|type_may_hold|_gf_invoke_lookup|jl_mt_assoc_by_type|chain_has_memberships|ml_matches|jl_apply_generic|jl_lookup_generic|cache_method|jl_type_infer|jl_compile' | head -30 >> $O
rm -rf $D
cat $O
