#!/bin/bash
# what the repair records: pairs on kept code after loads and a small session, on `base` and here (probes/pairs.jl).   tools-local/onnode.sh -c 4 -m 40G -t 1:00:00 -- bash <this>      logs/pairs<-LABEL>.log
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/pairs${LABEL:+-$LABEL}.log; : > $L
PORTS="using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations"
for a in base late; do ( export A=$a; source $H/common.sh; header; for f in "" --compile-by-facts=all; do s=${f:+ (all)}; for q in "TraitWorld|using TraitWorld" "the ports|$PORTS"; do IFS='|' read n e <<< "$q"; $J $f --project=$WORK -e "$e" > /dev/null 2>&1; $J $f --project=$WORK -e "include(\"$H/probes/pairs.jl\"); show_pairs(\"$a start$s\"); $e; show_pairs(\"$a $n$s\")"; done
  ( upstream; $J $f --project=$UP -e "include(\"$H/probes/pairs.jl\"); using CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5; show_pairs(\"$a upstream$s\")" ); done ) >> $L 2>&1; done; grep PAIRS $L
