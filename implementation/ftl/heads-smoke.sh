#!/bin/bash
# FT-L: the merged heads (julia-next, TraitWorld) after the rebuild: corpus rows W1 and W2, a few gates, then E-588.
#     tools-local/onnode.sh -c 8 -t 2:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=/p/projects/coen/julia-trait-bound
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
L=$H/logs/${1:-heads}-smoke.log
echo "# heads $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia-next $(git -C $W/julia-next log -1 --format=%h) TraitWorld $(git -C $W/TraitWorld log -1 --format=%h)" > $L
JULIA_DEPOT_PATH=$W/wt/ftl-depot-heads:$W/.julia-depot: nice -n 10 $W/julia-next/julia --startup-file=no --project=$W/TraitWorld $R/experiments/implementation/must-refuse/run.jl W1 W2 R8 R9 R10 R11 >> $L 2>&1
for g in 'n76_*' 'n25_*' 'n56_*' 'n72_*'; do JT=julia-next LIB=TraitWorld bash $H/gates.sh ${1:-heads}-${g%_*} "$g" >> $L 2>&1; done
grep -E "^(W1|W2|R8|R9|R10|R11|rows:|gates:)" $L
