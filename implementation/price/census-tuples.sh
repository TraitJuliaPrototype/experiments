#!/bin/bash
# census-tuples.sh: census-tuples.jl on upstream's packages (plain v1.13.2) and on the library and the ports.   tools-local/onnode.sh -c 4 -m 24G -t 30:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/census-tuples.log
{ ( export A=plain; source $H/common.sh; header; $J --project=$R/wt/ux1-root/work-plain $H/census-tuples.jl CSV,DataFrames,CairoMakie,OrdinaryDiffEqTsit5 2>&1 )
( export A=base; source $H/common.sh; header; $J --project=$WORK $H/census-tuples.jl TraitWorld,TraitCSV,TraitTables,TraitMakie,TraitDifferentialEquations 2>&1 ); } | cut -c1-400 > $L; grep -E "SUM|load" $L
