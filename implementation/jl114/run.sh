#!/bin/bash
R=/p/projects/coen/julia-trait-bound; P=/p/tmp/$USER/tw/jl114; H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); source $R/env.sh >/dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TMPDIR=$P/tmp JULIA_DEPOT_PATH=$P/depot:$R/.julia-depot: JULIA_NUM_PRECOMPILE_TASKS=8; mkdir -p $P/tmp $P/depot
JT=$R/wt/tjoin-julia; LIB=$R/wt/tjoin-tw; J="$JT/julia --startup-file=no --project=$LIB"
echo "node $(hostname) julia $(git -C $JT rev-parse --short=10 HEAD) TraitWorld $(git -C $LIB rev-parse --short HEAD)"
$JT/julia --startup-file=no $H/plain.jl > $P/plain-tjoin.log 2>&1 &
timeout 900 $J -e 'using TraitWorld' 2>&1 | tail -3
timeout 300 $J $H/traits.jl > $P/default.log 2>&1 & 
timeout 300 $J --compile-by-facts=all $H/traits.jl > $P/all.log 2>&1 &
wait; echo done
