#!/bin/bash
# chk1-review: the first round's ports with arch2's rows, on a library.  LIB=<tree or path> ports.sh <label>
H=$(cd "$(dirname "$0")" && pwd); cd "$H"; source ./common.sh; A=$H/../arch2; b=$(basename $LIB)
one() { { header; timeout 2000 $J --project=$LIB $A/check.jl "$2" ../../../arch2/tier.jl,trait.jl $3; echo "exit $?"; } > logs/ports-$1-$L-$b.log 2>&1; grep -h "^MODULE\|rror:" logs/ports-$1-$L-$b.log | cut -c1-200 | sed "s/^/$b /"; }
L=$1; one containers ../chk1/first/containers TraitCounters,TraitHeaps & one toml ../chk1/first/toml TraitTOML & one stats ../chk1/${ST:-first-r}/stats TraitStatistics & wait
