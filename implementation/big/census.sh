#!/bin/bash
# census.sh: the ownership and edge census (census.jl) on one arm.  ARM=plain|next tools-local/onnode.sh -c 4 -t 20:00 -- env ARM=plain bash <this>
source "$(dirname "$0")/env.sh"
[ $ARM = next ] && P="TraitWorld,TraitCSV,TraitTables,TraitMakie,TraitDifferentialEquations" || P="CSV,DataFrames,CairoMakie,OrdinaryDiffEqTsit5"
{ head_of; $J $D/census.jl $P 2>&1; } > $D/logs/census-$ARM${CENSUS_FAMILIES:+-families}.log
tail -3 $D/logs/census-$ARM${CENSUS_FAMILIES:+-families}.log
