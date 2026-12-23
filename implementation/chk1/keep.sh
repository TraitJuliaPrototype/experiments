#!/bin/bash
# chk1 (E-961): the three first-round ports with only the given rows (CO, ST: other sources) of ../arch2/tier.jl entered ("0": none).    keep.sh <label> <i,j,…>
cd "$(dirname "$0")"; export KEEP=$2
TAIL=1 bash one.sh ../arch2/check.jl k-containers-$1 ../chk1/${CO:-first}/containers ../../../arch2/tier.jl,trait.jl TraitCounters,TraitHeaps &
TAIL=1 bash one.sh ../arch2/check.jl k-toml-$1 ../chk1/first/toml ../../../arch2/tier.jl,trait.jl TraitTOML &
TAIL=1 bash one.sh ../arch2/check.jl k-stats-$1 ../chk1/${ST:-first-r}/stats ../../../arch2/tier.jl,trait.jl TraitStatistics &
wait; echo "KEEP=$KEEP"; grep -h "^MODULE" logs/check-k-*-$1-$(basename ${LIB:-chk1-tw}).log | cut -c1-200
