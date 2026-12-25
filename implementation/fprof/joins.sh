#!/bin/bash
# joins.sh: joins.jl in v1.13.2 and in the build, plainly and by facts; the files must be equal.  And gate n336 on the build before and after.
D=$(cd "$(dirname "$0")" && pwd); X=/p/projects/coen/julia-trait-bound/wt/firstuse-tmp; T=$(mktemp -d -p $X/fprof); L=$D/logs/joins.log
( export A=plain; source $D/../price/common.sh; $J $D/joins.jl $T/v ) > $T/lv & ( export A=price-lab; source $D/../price/common.sh; $J $D/joins.jl $T/p ) > $T/lp & ( export A=price-lab; source $D/../price/common.sh; $J --compile-by-facts=all $D/joins.jl $T/f ) > $T/lf & 
for a in stage price-lab; do ( export A=$a; source $D/../price/common.sh; { echo "gate n336 on:"; header; $J $D/../gates/n336_type_joins_are_constants.jl; echo "exit $?"; } > $T/g-$a 2>&1 ) & done; wait
{ cat $T/lv; for x in p f; do cmp $T/v $T/$x && echo "$x: equal to v1.13.2 ($(wc -l < $T/$x) lines)"; done; cat $T/g-stage $T/g-price-lab; } > $L 2>&1
