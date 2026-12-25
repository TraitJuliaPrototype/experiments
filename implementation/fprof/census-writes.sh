#!/bin/bash
# census-writes.sh: census-writes.jl on upstream's packages (v1.13.2) and on the library and the ports.   tools-local/onnode.sh -c 4 -m 24G -t 15:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); P=$D/../price
{ ( export A=plain; source $P/common.sh; header; $J --project=$R/wt/ux1-root/work-plain $D/census-writes.jl CSV,DataFrames,CairoMakie,OrdinaryDiffEqTsit5 2>&1 ) &
( export A=stage; source $P/common.sh; header; $J --project=$WORK $D/census-writes.jl TraitWorld,TraitCSV,TraitTables,TraitMakie,TraitDifferentialEquations 2>&1 ) &
( export A=plain; source $P/common.sh; echo CONTROL; PLANT=1 $J --project=$R/wt/ux1-root/work-plain $D/census-writes.jl CSV 2>&1 | grep -E 'SUM|ROW' | sed 's/^/CONTROL /' ) & wait; } | cut -c1-400 > $D/logs/census-writes.log
