#!/bin/bash
# The stage's gates and n336 on an arm: logs/gates-<A>.log.   A=<arm> tools-local/onnode.sh -c 8 -m 40G -t 0:20:00 -- bash <this>
source "$(dirname "$0")/common.sh"; L=$H/logs/gates-$A.log; export J LIB
{ header; for g in $H/../gates/n40[5-9]_*.jl $H/../gates/n336_*.jl; do for f in "" --compile-by-facts=all; do P=$LIB; grep -q "^# project: TraitWorld" $g || P=$H/..; r=$(timeout -s KILL 120 $J $f --project=$P $g 2>&1 | grep -v "^\s*@\|^Stacktrace" | tail -3 | tr '\n' ' ' | cut -c1-260); echo "$(basename $g .jl) ${f:-product}: ${r:-DOES NOT END (120 s)}"; done; done; } > $L; cat $L
