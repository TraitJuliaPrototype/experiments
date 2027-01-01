#!/bin/bash
# Steps 3 and 4. onnode.sh -c 6 -- bash rest.sh
source "$(dirname "$0")/common.sh"
jl v $H/symb.jl plain > $L/symb-v.log 2>&1
jl n $H/symb.jl > $L/symb-n.log 2>&1
jl r $H/symb.jl > $L/symb-r.log 2>&1
for t in ForwardDiff Enzyme Mooncake Symbolics; do
  for b in v n r; do
    tw=""; [ $b != v ] && tw=trait
    for mode in time log; do jl $b $H/inval.jl $t $mode $tw > $L/inval-$b-$t-$mode.log 2>&1; done
    # on the builds, the plain program too, as v1.13.2 runs it
    [ $b != v ] && for mode in time log; do jl $b $H/inval.jl $t $mode > $L/inval-$b-plain-$t-$mode.log 2>&1; done
  done
done
grep -h '^TIMES\|^ENDED' $L/inval-*.log
