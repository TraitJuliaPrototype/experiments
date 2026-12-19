#!/bin/bash
# m305 review (E-629), the second round: the generator's probes, open issue 307's two orders, the cached code's order,
# a long decreasing integer, on the fix; the controls on next; the plain baseline on vanilla.
#     tools-local/onnode.sh -c 4 -m 16G -t 1:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
L=$H/logs/plain-vanilla.log
echo "# plain_lockgen on julia-vanilla ($(git -C $R/julia-vanilla log -1 --format=%h)) $(date -Is) $(hostname)" > $L
timeout 120 nice -n 10 $R/julia-vanilla/julia --startup-file=no $H/cases/plain_lockgen.jl >> $L 2>&1; echo "exit $?" >> $L
cat $L
PLIMIT=120 bash $H/probes.sh fix2 wt/m305-julia lockgen_dbg lockgen2 o307a o307b order_a order_b constleft
NDOWN=400 PLIMIT=300 bash $H/probes.sh fix-n400 wt/m305-julia intdown
PLIMIT=90 bash $H/probes.sh next julia-next lockgen_dbg lockgen2 o307a o307b foldplain foldgrow
